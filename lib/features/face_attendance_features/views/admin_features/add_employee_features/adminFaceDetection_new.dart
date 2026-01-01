import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../localData/face_localdata.dart';

class AdminFaceDetectionNew extends StatefulWidget {
  final int fontorback;

  AdminFaceDetectionNew({Key? key, required this.fontorback}) : super(key: key);

  @override
  _AdminFaceDetectionNewState createState() => _AdminFaceDetectionNewState();
}

class _AdminFaceDetectionNewState extends State<AdminFaceDetectionNew> {
  List<Face> _faces = [];
  late CameraController _controller;
  late FaceDetector _faceDetector;
  bool _isValidFace = false;
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  bool _isStreaming = false;

  // Camera selection
  List<CameraDescription> cameras = [];
  CameraLensDirection _currentLensDirection = CameraLensDirection.front;

  // Initialize validation rectangle with a default value
  double _validationSize = 512;
  late double _validationwidthSize;
  late double _validationheightSize;
  double sx = 0, sy = 0;

  // Face oval dimensions
  double _ovalWidth = 320.w;
  double _ovalHeight = 400.h;

  // Fix: Initialize _validationRect with a default value to avoid late initialization error
  Rect _validationRect = Rect.zero;

  InputImageRotation? tempRotation;

  //new logic
  List<File> allFiles = [];
  bool _headMovementStarted = false;
  bool _headMovementCompleted = false;
  bool _isMovingLeft = false;
  bool _isMovingRight = false;
  double _initialHeadAngle = 0.0;
  int _movementSteps = 0;
  String _currentInstruction = "";

  @override
  void initState() {
    super.initState();
    _currentInstruction = AppLocalizations.of(context)!.turnYourHeadLeft;
    _currentLensDirection = (widget.fontorback == 0)
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    _requestCameraPermission();
  }

  // @override
  // void dispose() {
  //   try {
  //     // First stop the stream if running (with a non-awaited call)
  //     if (_controller!.value.isInitialized && _isStreaming) {
  //       _controller?.stopImageStream().then((_) {
  //         debugPrint('Camera stream stopped in dispose');
  //       }).catchError((error) {
  //         debugPrint('Error stopping camera stream in dispose: $error');
  //       });
  //       // Update flag immediately regardless of async result
  //       _isStreaming = false;
  //     }
  //
  //     // Then dispose the controller
  //     if (_controller!.value.isInitialized) {
  //       _controller!.dispose();
  //     }
  //
  //     // Close the detector
  //     _faceDetector!.close();
  //   } catch (e) {
  //     debugPrint("Error during dispose: $e");
  //   }
  //   super.dispose();
  // }

  @override
  void dispose() {
    try {
      if (_controller != null && _controller!.value.isInitialized) {
        _controller?.stopImageStream().then((_) {
          debugPrint('Camera stream stopped in dispose');
        }).catchError((error) {
          debugPrint('Error stopping camera stream in dispose: $error');
        });

        _isStreaming = false;
      }
    } catch (e) {
      debugPrint("Error stopping camera stream in dispose: $e");
      _isStreaming = false;
    }

    try {
      if (_controller != null && _controller!.value.isInitialized) {
        _controller?.dispose();
      }
    } catch (e) {
      debugPrint("Error disposing camera controller: $e");
    }

    try {
      if (_faceDetector != null) {
        _faceDetector!.close();
      }
    } catch (e) {
      debugPrint("Error closing face detector: $e");
    }

    try {
      super.dispose();
    } catch (e) {
      debugPrint("Error in super.dispose(): $e");
    }
  }

  Future<void> _initializeDetector() async {
    _faceDetector = GoogleMlKit.vision.faceDetector(
      FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableContours: true,
        enableLandmarks: true,
        enableClassification: true,
        enableTracking: true,
        minFaceSize: 0.9,
      ),
    );
  }

  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  Future<void> _startCameraStream() async {
    if (!mounted || (_controller != null && !_controller!.value.isInitialized))
      return;

    if (_isStreaming) {
      // Already streaming, no need to start again
      return;
    }

    try {
      await _controller!.startImageStream(_processCameraImage);
      setState(() => _isStreaming = true);
      debugPrint('Camera stream started');
    } catch (e) {
      debugPrint("Error starting camera stream: $e");
      // Handle the error gracefully
      setState(() => _isStreaming = false);
    }
  }

  Future<void> _stopCameraStream() async {
    if (!mounted || _controller == null || !_controller!.value.isInitialized)
      return;

    // if (!_isStreaming) {
    //   // Already stopped, no need to stop again
    //   return;
    // }

    try {
      await _controller!.stopImageStream();
      setState(() => _isStreaming = false);
      debugPrint('Camera stream stopped');
    } catch (e) {
      debugPrint("Error stopping camera stream: $e");
      // Assume the stream is stopped anyway to prevent issues
      setState(() => _isStreaming = false);
    }
  }

  Future<void> _requestCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;

    if (status.isDenied) {
      // showToast("We need camera access for face detection.");
      status = await Permission.camera.request();
    }

    if (status.isGranted) {
      // showToast("Camera permission granted.");
      _loadCameras();
    } else if (status.isPermanentlyDenied) {
      showToast(AppLocalizations.of(context)!.cameraPermissionPermanentlyDenied);
      await openAppSettings();
    } else {
      showToast("${AppLocalizations.of(context)!.cameraPermissionDenied}.");
    }
  }

  Future<void> _loadCameras() async {
    try {
      cameras = await availableCameras();
      await _initializeCamera();
    } catch (e) {
      debugPrint("Error loading cameras: $e");
    }
  }

  Future<void> _switchCamera() async {
    if (cameras.isEmpty) return;

    setState(() {
      _isCameraInitialized = false;
      _isValidFace = false;
    });

    await _stopCameraStream();
    await _controller!.dispose();
    // await Future.delayed(Duration(seconds: 1));

    // Toggle between front and back camera
    _currentLensDirection = _currentLensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;

    await _initializeCamera();
  }

  // Future<void> _initializeCamera() async {
  //   try {
  //     if (_cameras.isEmpty) {
  //       showToast("No cameras available");
  //       return;
  //     }
  //
  //     // Find the requested camera direction
  //     final selectedCamera = _cameras.firstWhere(
  //           (camera) => camera.lensDirection == _currentLensDirection,
  //       orElse: () => _cameras.first,
  //     );
  //
  //     _controller = CameraController(
  //       selectedCamera,
  //       ResolutionPreset.high,
  //       enableAudio: false,
  //       imageFormatGroup: Platform.isAndroid
  //           ? ImageFormatGroup.nv21
  //           : ImageFormatGroup.bgra8888,
  //     );
  //
  //     await _controller.initialize();
  //
  //     await turnFlashOff(0);
  //     if (!mounted) return;
  //
  //     await _initializeDetector();
  //
  //     await Future.delayed(Duration(milliseconds: 10));
  //
  //     setState(() {
  //       _isCameraInitialized = true;
  //     });
  //
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       if (!mounted) return;
  //       _calculateValidationRect();
  //       _startCameraStream();
  //     });
  //   } catch (e) {
  //     debugPrint("Error initializing camera: $e");
  //   }
  // }

  Future<void> _initializeCamera() async {
    print("initialize:Camera");
    try {
      if (cameras.isEmpty) {
        showToast(AppLocalizations.of(context)!.noCamerasAvailable);
        return;
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == _currentLensDirection,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      // Dispose existing controller if any
      if (_controller.value.isInitialized) {
        await _stopCameraStream();
        await _controller.dispose();
      }

      await _controller.initialize();

      // await turnFlashOff(0);

      if (!mounted) return;

      await _initializeDetector();

      await Future.delayed(Duration(milliseconds: 10));

      setState(() {
        _isCameraInitialized = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _calculateValidationRect();
        _startCameraStream();
      });

      debugPrint("Camera initialized successfully");
    } catch (e) {
      _cleanupCamera();
      debugPrint("Error initializing camera: $e");
    }
  }

  Future<void> _cleanupCamera() async {
    try {
      if (_isStreaming) {
        await _stopCameraStream();
      }
    } catch (e) {
      debugPrint('Error stopping stream during cleanup: $e');
    }

    try {
      
        if (_controller.value.isInitialized) {
          await _controller.dispose();
        }
       
    } catch (e) {
      debugPrint('Error disposing controller during cleanup: $e');
    
    }

    _isStreaming = false;
    _isCameraInitialized = false;
    _isProcessing = false;
    _isCapturing = false;
    _isValidFace = false;
    _faces = [];
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> turnFlashOff(int on) async {
    try {
      await _controller
          ?.setFlashMode(on == 1 ? FlashMode.always : FlashMode.off);
      print("Flash turned OFF");
    } catch (e) {
      print("Error setting flash mode: $e");
    }
  }

  void _calculateValidationRect() {
    if (!mounted || !_isCameraInitialized) return;

    final previewSize = _controller.value.previewSize;
    if (previewSize == null) return;

    // Get the actual preview size
    double previewWidth = previewSize.height;
    double previewHeight = previewSize.width;

    // Get the screen dimensions
    final screenSize = MediaQuery.of(context).size;
    double screenWidth = screenSize.width;
    double screenHeight = screenSize.height;

    // Calculate scaling factors
    double scaleX = screenWidth / previewWidth;
    double scaleY = screenHeight / previewHeight;
    sx = scaleX;
    sy = scaleY;

    // Set oval dimensions - make it slightly smaller than the screen width
    _ovalWidth = screenWidth * 0.8;
    _ovalHeight = _ovalWidth * 1.3; // Oval height is 1.3x the width

    // Set validation rectangle dynamically
    _validationwidthSize = previewWidth * 0.4 * scaleX;
    _validationheightSize = previewHeight * 0.5 * scaleY;

    // Update the validation rectangle
    setState(() {
      _validationRect = Rect.fromCenter(
        center: Offset(screenWidth / 2, screenHeight / 2),
        width: _ovalWidth,
        height: _ovalHeight,
      );
    });

    debugPrint('Preview Width: $previewWidth, Preview Height: $previewHeight');
    debugPrint('Screen Width: $screenWidth, Screen Height: $screenHeight');
    debugPrint('Validation Rect: $_validationRect');
    debugPrint(
      'widthXheight:${MediaQuery.sizeOf(context).width}X${MediaQuery.sizeOf(context).height}',
    );
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing || !_controller.value.isInitialized || !mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final InputImage inputImage = _getInputImage(image);

      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;

      setState(() {
        _faces = faces;
      });

      if (faces.isNotEmpty) {
        _validateFace(faces.first);
      } else {
        setState(() => _isValidFace = false);
      }
    } catch (e) {
      debugPrint("Face detection error: $e");
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  InputImage _getInputImage(CameraImage image) {
    final WriteBuffer allBytes = WriteBuffer();
    for (Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: _rotationFromCamera(),
        format: _getInputImageFormat(image.format.group),
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  InputImageFormat _getInputImageFormat(ImageFormatGroup formatGroup) {
    if (Platform.isAndroid) {
      return InputImageFormat.nv21;
    } else if (Platform.isIOS) {
      return InputImageFormat.bgra8888;
    } else {
      throw Exception("Unsupported platform");
    }
  }

  InputImageRotation _rotationFromCamera() {
    // For front camera, we need to adjust the rotation

    final sensorOrientation = _controller.description.sensorOrientation;

    final isFrontCamera =
        _controller.description.lensDirection == CameraLensDirection.front;

    // Adjust rotation based on camera direction and sensor orientation

    switch (sensorOrientation) {
      case 90:
        tempRotation = InputImageRotation.rotation90deg;

        return InputImageRotation.rotation90deg;

      case 180:
        tempRotation = InputImageRotation.rotation180deg;

        return InputImageRotation.rotation180deg;

      case 270:
        tempRotation = InputImageRotation.rotation270deg;

        return InputImageRotation.rotation270deg;

      default:
        tempRotation = InputImageRotation.rotation0deg;

        return InputImageRotation.rotation0deg;
    }
  }

  void _validateFace(Face face) {
    if (!mounted) return;

    // Get the face bounding box
    final faceRect = face.boundingBox;

    // Check if the face bounding box is within the validation rectangle
    final isFaceInside = _validationRect.overlaps(faceRect);
    print("isFaceInside : $isFaceInside");

    // Check face orientation
    // final isFrontal = (face.headEulerAngleY?.abs() ?? 90) < 12 &&
    //     (face.headEulerAngleX?.abs() ?? 90) < 12;
    final isFrontal = isFrontalFace(face);

    print("isFrontal : $isFrontal");

    // Check if eyes are open
    // final eyesOpen = (face.leftEyeOpenProbability ?? 0) > 0.1 &&
    //     (face.rightEyeOpenProbability ?? 0) > 0.1;
    // print("eyesOpen : $eyesOpen");
    final eyesOpen = true;
    // Head movement validation for liveness detection
    if (isFaceInside && eyesOpen && !_headMovementCompleted) {
      _processHeadMovement(face);
    }

    setState(() {
      _isValidFace =
          isFaceInside && isFrontal && eyesOpen && _headMovementCompleted;
    });

    if (_isValidFace && !_isCapturing) {
      // Wait for face to be stable before capturing
      Future.delayed(const Duration(seconds: 2), _captureValidImage);
    }
  }

  bool isFrontalFace(
    Face face, {
    double maxYawDeg = 12, // left-right
    double maxPitchDeg = 12, // up-down
    double maxRollDeg = 10, // tilt
  }) {
    final yaw = face.headEulerAngleY;
    final pitch = face.headEulerAngleX;
    final roll = face.headEulerAngleZ;

    // If any angle is missing, treat as not frontal
    if (yaw == null || pitch == null || roll == null) return false;

    return yaw.abs() <= maxYawDeg &&
        pitch.abs() <= maxPitchDeg &&
        roll.abs() <= maxRollDeg;
  }

  void _processHeadMovement(Face face) {
    print('process head movement');
    final headAngleY = face.headEulerAngleY ?? 0.0;

    if (!_headMovementStarted) {
      // Initialize head movement detection
      _initialHeadAngle = headAngleY;
      _headMovementStarted = true;
      setState(() {
        _currentInstruction = AppLocalizations.of(context)!.turnYourHeadLeft;
      });
      return;
    }

    // Calculate angle difference from initial position
    final angleDifference = headAngleY - _initialHeadAngle;

    switch (_movementSteps) {
      case 0: // Waiting for left movement
        // if (angleDifference > 8 &&angleDifference<16) { // Head turned left
        if (angleDifference > 8) {
          // Head turned left
          _movementSteps = 1;
          setState(() async {
            _isMovingLeft = true;
            _currentInstruction = AppLocalizations.of(context)!.goodNowTurnSlightlyRight;
            // final XFile image = await _controller.takePicture();
            // File? croppedFile= await XFileToImageCropAndReturnFile(image);
            // if(croppedFile!=null)allFiles.add(croppedFile);
          });
        }
        break;

      case 1: // Waiting for right movement
        // if (angleDifference < -8&&angleDifference>-16) { // Head turned right
        if (angleDifference < -8) {
          // Head turned right
          _movementSteps = 2;
          setState(() async {
            _isMovingRight = true;
            _currentInstruction = AppLocalizations.of(context)!.perfectNowLookStraight;
            // final XFile image = await _controller.takePicture();
            // File? croppedFile= await XFileToImageCropAndReturnFile(image);
            // if(croppedFile!=null)allFiles.add(croppedFile);
          });
        }
        break;

      case 2: // Waiting for center position
        if (angleDifference.abs() < 10) {
          // Head back to center
          setState(() async {
            _headMovementCompleted = true;
            _currentInstruction = "${AppLocalizations.of(context)!.livenessVerified}...";
          });
        }
        break;
    }
  }

  // void _validateFace(Face face) {
  //   if (!mounted) return;
  //
  //   // Get the face bounding box
  //   final faceRect = face.boundingBox;
  //
  //   // Check if the face bounding box is within the validation rectangle
  //   final isFaceInside = _validationRect.overlaps(faceRect);
  //
  //   // Check face orientation
  //   final isFrontal = (face.headEulerAngleY?.abs() ?? 90) < 20 &&
  //       (face.headEulerAngleX?.abs() ?? 90) < 20;
  //
  //   // Always consider eyes as open to simplify validation
  //   final eyesOpen = true;
  //
  //   setState(() {
  //     _isValidFace = isFaceInside && isFrontal && eyesOpen;
  //   });
  //
  //   if (_isValidFace && !_isCapturing) {
  //     // Wait for face to be stable before capturing
  //     Future.delayed(const Duration(seconds: 2), _captureValidImage);
  //   }
  // }

  Future<void> _captureValidImage() async {
    if (!_isValidFace || !_isCameraInitialized || _isCapturing || !mounted) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      // Stop the image stream before taking picture
      await _stopCameraStream();

      // Small delay to ensure the stream is stopped
      await Future.delayed(const Duration(milliseconds: 700));

      // Take the picture
      final XFile image = await _controller.takePicture();
      final XFile image1 = await _controller.takePicture();
      final XFile image2 = await _controller.takePicture();
      File? croppedFile1 = await XFileToImageCropAndReturnFile(image1);
      File? croppedFile2 = await XFileToImageCropAndReturnFile(image2);
      if (croppedFile1 != null) allFiles.add(croppedFile1);
      if (croppedFile2 != null) allFiles.add(croppedFile2);
      print('capturingEnd');

      File? imageFile;

      if (Platform.isAndroid) {
        imageFile = File(image.path);
      } else if (Platform.isIOS) {
        final Directory tempDir = await getTemporaryDirectory();
        final String newPath =
            '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageFile = await File(image.path).copy(newPath);
        // Navigator.pop(context, imageFile);
        // return;
      }

      print('Image file path: ${imageFile?.path}');

// Process the image
      final croppedFace = await cropFace(imageFile!);
      final croppedFace2 = await cropFace2(imageFile!);
      print('cropped Face ${croppedFace?.path ?? "no path"}');

      // imageFile = await resizeImage(imageFile);
      // Return the result
      print('sony0');
      allFiles.add(croppedFace2!);
      print('sony1');
      allFiles.add(croppedFace!);
      print('sony2');

      for (var f in allFiles) {
        print('all files : ${f.path}');
      }
      if (mounted) {
        Navigator.pop(context, allFiles);
      }
    } catch (e) {
      debugPrint("Error capturing image: $e");

      // Restart the stream if an error occurs
      if (mounted && _controller.value.isInitialized) {
        await _startCameraStream();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  Future<File> resizeImage(File imageFile) async {
    // Read image bytes
    final bytes = await imageFile.readAsBytes();

    // Decode image
    img.Image? image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    // Resize to 200x200
    img.Image resized = img.copyResize(image, width: 200, height: 200);

    // Encode to jpg/png
    final resizedBytes = img.encodeJpg(resized, quality: 90);

    // Save to new file
    final resizedFile = File('${imageFile.path}_200x200.jpg')
      ..writeAsBytesSync(resizedBytes);

    return resizedFile;
  }

  Future<File?> XFileToImageCropAndReturnFile(XFile temp) async {
    File? imageFile;

    if (Platform.isAndroid) {
      imageFile = File(temp.path);
    } else if (Platform.isIOS) {
      // On iOS, image.path might point to a temporary directory. Copy it to a new location if needed.
      final Directory tempDir = await getTemporaryDirectory();
      final String newPath =
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      imageFile = await File(temp.path).copy(newPath);
      // Navigator.pop(context, imageFile);
      // return;
    }
    final croppedFace = await cropFace(imageFile!);
    return croppedFace;
  }

  Future<InputImage?> convertFileToInputImage(File imgFile) async {
    try {
      // Step 1: Read image bytes
      final Uint8List imageBytes = await imgFile.readAsBytes();

      // Step 2: Decode image to get width/height
      final img.Image? decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) {
        print('Failed to decode image');
        return null;
      }

      // Step 3: Convert to BGRA8888 only for iOS
      Uint8List finalBytes = imageBytes;
      InputImageFormat format = InputImageFormat.nv21;
      int bytesPerRow = decodedImage.width * 3; // default

      if (Platform.isIOS) {
        finalBytes = convertToBGRA8888(decodedImage);
        format = InputImageFormat.bgra8888;
        bytesPerRow = decodedImage.width * 4; // 4 bytes per pixel for BGRA
      }

      // Step 4: Construct metadata
      final InputImageMetadata metadata = InputImageMetadata(
        size: Size(
          decodedImage.width.toDouble(),
          decodedImage.height.toDouble(),
        ),
        rotation: tempRotation!, // or set via EXIF
        format: format,
        bytesPerRow: bytesPerRow,
      );

      // Step 5: Create InputImage
      final inputImage = InputImage.fromBytes(
        bytes: finalBytes,
        metadata: metadata,
      );

      print('InputImage created: ${metadata.toJson()}');
      return inputImage;
    } catch (e, stack) {
      print('Error creating InputImage: $e');
      print('Stacktrace:\n$stack');
      return null;
    }
  }

  Uint8List convertToBGRA8888(img.Image image) {
    final int length = image.width * image.height * 4;
    final Uint8List bgraBytes = Uint8List(length);
    int index = 0;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        bgraBytes[index++] = pixel.b.toInt();
        bgraBytes[index++] = pixel.g.toInt();
        bgraBytes[index++] = pixel.r.toInt();
        bgraBytes[index++] = pixel.a.toInt();
      }
    }

    return bgraBytes;
  }

  // Future<File?> cropFace(
  //     File imgFile, {
  //       double paddingPercentage = 0.2,
  //       int outputSize = 160,
  //     }) async {
  //   try {
  //     print('Loading image from: ${imgFile.path}');
  //     InputImage? inputImage;
  //     if (Platform.isIOS) {
  //       inputImage = await convertFileToInputImage(imgFile);
  //     } else if (Platform.isAndroid) {
  //       inputImage = InputImage.fromFile(imgFile);
  //     }
  //     print('inputImage : ${inputImage!.bytes} ${inputImage!.filePath} ${inputImage!.type} ${inputImage!.metadata}');
  //     print('Image loaded and converted to InputImage.');
  //
  //     final faces = await _faceDetector.processImage(inputImage!);
  //     print('Number of faces detected: ${faces.length}');
  //
  //     if (faces.isEmpty) {
  //       print('No faces detected in the image.');
  //       return null;
  //     }
  //
  //     final imageBytes = await imgFile.readAsBytes();
  //     print('Image bytes read. Length: ${imageBytes.length}');
  //
  //     final image = img.decodeImage(imageBytes);
  //     if (image == null) {
  //       print('Failed to decode the image.');
  //       return null;
  //     }
  //     print('Image decoded. Width: ${image.width}, Height: ${image.height}');
  //
  //     final face = faces.first;
  //     final rect = face.boundingBox;
  //
  //     print('Detected face bounding box: ${rect.toString()}');
  //
  //     if (rect.width <= 0 || rect.height <= 0) {
  //       print('Invalid face dimensions: ${rect.width}x${rect.height}');
  //       return null;
  //     }
  //
  //     // Dynamic padding based on face size
  //     final padding = max(rect.width, rect.height) * paddingPercentage;
  //     print('Calculated padding: $padding');
  //
  //     final expandedRect = Rect.fromLTRB(
  //       rect.left - padding,
  //       rect.top - padding,
  //       rect.right + padding,
  //       rect.bottom + padding,
  //     );
  //
  //     print('Expanded face rectangle: ${expandedRect.toString()}');
  //
  //     // Clamp to image bounds
  //     final x = expandedRect.left.toInt().clamp(0, image.width - 1);
  //     final y = expandedRect.top.toInt().clamp(0, image.height - 1);
  //     final width = expandedRect.width.toInt().clamp(1, image.width - x);
  //     final height = expandedRect.height.toInt().clamp(1, image.height - y);
  //
  //     print('Cropping with: x=$x, y=$y, width=$width, height=$height');
  //
  //     final croppedFace = img.copyCrop(
  //       image,
  //       x: x,
  //       y: y,
  //       width: width,
  //       height: height,
  //     );
  //
  //     print('Face cropped. Cropped size: ${croppedFace.width}x${croppedFace.height}');
  //
  //     final resizedFace = img.copyResize(
  //       croppedFace,
  //       width: outputSize,
  //       height: outputSize,
  //     );
  //
  //     print('Face resized to: ${resizedFace.width}x${resizedFace.height}');
  //
  //     final outputPath = imgFile.path.replaceAllMapped(
  //       RegExp(r'(\.\w+)$'),
  //           (match) => '_face${match.group(1)}',
  //     );
  //
  //     print('Saving cropped face to: $outputPath');
  //
  //     final croppedFile = File(outputPath);
  //     await croppedFile.writeAsBytes(img.encodeJpg(resizedFace));
  //
  //     print('Cropped face saved successfully.');
  //     return croppedFile;
  //   } catch (e, stack) {
  //     print("Error cropping face: $e");
  //     print("Stacktrace:\n$stack");
  //     return null;
  //   }
  // }

  Future<File?> cropFace(
    File imgFile, {
    double paddingPercentage = 0.2,
    int outputSize = 160,
  }) async {
    try {
      // await CustomAlertDialog().showAlertDialogForWidget(title: "RawImage", widget: Image.file(imgFile));
      // await Future.delayed(Duration(minutes: 1));
      print('Loading image from: ${imgFile.path}');
      InputImage? inputImage;
      if (Platform.isIOS) {
        inputImage = await convertFileToInputImage(imgFile);
      } else if (Platform.isAndroid) {
        inputImage = InputImage.fromFile(imgFile);
      }
      print(
          'inputImage : ${inputImage!.bytes} ${inputImage!.filePath} ${inputImage!.type} ${inputImage!.metadata}');
      print('Image loaded and converted to InputImage.');

      final faces = await _faceDetector.processImage(inputImage!);
      print('Number of faces detected: ${faces.length}');

      if (faces.isEmpty) {
        print('No faces detected in the image.');
        return null;
      }

      final imageBytes = await imgFile.readAsBytes();
      print('Image bytes read. Length: ${imageBytes.length}');

      final image = img.decodeImage(imageBytes);
      if (image == null) {
        print('Failed to decode the image.');
        return null;
      }
      print('Image decoded. Width: ${image.width}, Height: ${image.height}');

      final face = faces.first;
      // final rect = face.boundingBox;
      final rect = hybridFaceRect(face);
      print('Detected face bounding box: ${rect.toString()}');

      if (rect.width <= 0 || rect.height <= 0) {
        print('Invalid face dimensions: ${rect.width}x${rect.height}');
        return null;
      }

      // Dynamic padding based on face size
      final padding = max(rect.width, rect.height) * paddingPercentage;
      print('Calculated padding: $padding');

      final expandedRect = Rect.fromLTRB(
        rect.left - padding,
        rect.top - padding,
        rect.right + padding,
        rect.bottom + padding,
      );

      print('Expanded face rectangle: ${expandedRect.toString()}');

      // Clamp to image bounds
      final x = expandedRect.left.toInt().clamp(0, image.width - 1);
      final y = expandedRect.top.toInt().clamp(0, image.height - 1);
      final width = expandedRect.width.toInt().clamp(1, image.width - x);
      final height = expandedRect.height.toInt().clamp(1, image.height - y);

      print('Cropping with: x=$x, y=$y, width=$width, height=$height');

      final croppedFace = img.copyCrop(
        image,
        x: x,
        y: y,
        width: width,
        height: height,
      );

      print(
          'Face cropped. Cropped size: ${croppedFace.width}x${croppedFace.height}');

      final img.Image resizedFace = (width >= height)
          ? img.copyResize(
              croppedFace,
              width: outputSize,
            )
          : img.copyResize(
              croppedFace,
              height: outputSize,
            );

      print('Face resized to: ${resizedFace.width}x${resizedFace.height}');

      final croppedPath = imgFile.path.replaceAllMapped(
        RegExp(r'(\.\w+)$'),
        (match) => '_face${match.group(1)}',
      );
      final croppedFile = File(croppedPath);
      await croppedFile.writeAsBytes(img.encodeJpg(resizedFace));
      if (Platform.isIOS) {
        return croppedFile;
      }

      final outFile = await saveWithWhiteBackground(
          srcBytes: await File(croppedPath).readAsBytes(),
          outW: 160,
          outH: 160,
          savePath: croppedPath.replaceAll(RegExp(r'\.\w+$'), '_white.png'),
          w: 0);

      // print('Saving cropped face to: $outputPath');

      final finalFile = outFile;
      // await croppedFile.writeAsBytes(img.encodeJpg(resizedFace));
      print('Cropped image file : ${finalFile.path}');
      // await CustomAlertDialog().showAlertDialogForWidget(title: "Cropped Image", widget: Image.file(finalFile,width: 160,height: 160,));
      // await Future.delayed(Duration(minutes: 5));

      print('Cropped face saved successfully.');
      return finalFile;
    } catch (e, stack) {
      print("Error cropping face: $e");
      print("Stacktrace:\n$stack");
      return null;
    }
  }

  Future<File?> cropFace2(
    File imgFile, {
    double paddingPercentage = 0.6,
    int outputSize = 200,
  }) async {
    try {
      // --- Step 1: Convert File to InputImage ---
      InputImage? inputImage;
      if (Platform.isIOS) {
        inputImage = await convertFileToInputImage(imgFile);
      } else if (Platform.isAndroid) {
        inputImage = InputImage.fromFile(imgFile);
      }

      if (inputImage == null) {
        print('Failed to convert image to InputImage.');
        return null;
      }

      // --- Step 2: Detect faces ---
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        print('No faces detected in the image.');
        return null;
      }

      // --- Step 3: Read and decode image ---
      final imageBytes = await imgFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        print('Failed to decode the image.');
        return null;
      }

      // --- Step 4: Get the first face bounding box ---
      final face = faces.first;
      final rect = hybridFaceRect(face); // Your custom function
      if (rect.width <= 0 || rect.height <= 0) {
        print('Invalid face dimensions: ${rect.width}x${rect.height}');
        return null;
      }

      // --- Step 5: Calculate padding and shift ---
      final padding = max(rect.width, rect.height) * paddingPercentage;

      final shiftX = padding * 0.08;
      final shiftY = padding * 0.08;

      final left = (rect.left - padding + shiftX).clamp(0, image.width - 1);
      final top = (rect.top - padding + shiftY).clamp(0, image.height - 1);
      final right = (rect.right + padding + shiftX).clamp(0, image.width - 1);
      final bottom =
          (rect.bottom + padding + shiftY).clamp(0, image.height - 1);

      final cropWidth = (right - left).toInt();
      final cropHeight = (bottom - top).toInt();
      final squareSize = min(cropWidth, cropHeight);

      // --- Step 6: Crop the face ---
      final croppedFace = img.copyCrop(
        image,
        x: left.toInt(),
        y: top.toInt(),
        width: squareSize,
        height: squareSize,
      );

      // --- Step 7: Resize to output size ---
      final resizedFace = img.copyResize(
        croppedFace,
        width: outputSize,
        height: outputSize,
      );

      // --- Step 8: Save the cropped face ---
      final croppedPath = imgFile.path.replaceAllMapped(
        RegExp(r'(\.\w+)$'),
        (match) => '_face${match.group(1)}',
      );
      final croppedFile = File(croppedPath);
      await croppedFile.writeAsBytes(img.encodeJpg(resizedFace));

      print('Face cropped and saved: ${croppedFile.path}');
      return croppedFile;
    } catch (e, stack) {
      print("Error cropping face: $e");
      print("Stacktrace:\n$stack");
      return null;
    }
  }

  Future<File> saveWithWhiteBackground({
    required Uint8List srcBytes,
    required int outW,
    required int outH,
    required String savePath,
    required int w,
  }) async {
    // 1) Decode source image
    final ui.Codec codec = await ui.instantiateImageCodec(srcBytes);
    final ui.FrameInfo fi = await codec.getNextFrame();
    final ui.Image src = fi.image;
    debugPrint('[WhiteBG] src: ${src.width}x${src.height}');

    // 2) Prepare recorder + canvas
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final Size canvasSize = Size(outW.toDouble(), outH.toDouble());

    // 3) Fill background white
    final paintWhite = Paint()
      ..color = w == 1 ? Colors.white : Colors.transparent;
    canvas.drawRect(Offset.zero & canvasSize, paintWhite);

    // 4) Compute scale to fit and center
    final double scale = _fitScale(
      srcW: src.width.toDouble(),
      srcH: src.height.toDouble(),
      dstW: outW.toDouble(),
      dstH: outH.toDouble(),
    );
    final double drawW = src.width * scale;
    final double drawH = src.height * scale;
    final double dx = (outW - drawW) / 2.0;
    final double dy = (outH - drawH) / 2.0;

    final srcRect =
        Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble());
    final dstRect = Rect.fromLTWH(dx, dy, drawW, drawH);

    // 5) Draw source into destination rect
    canvas.drawImageRect(src, srcRect, dstRect, Paint());

    // 6) Finalize picture → ui.Image → PNG bytes
    final ui.Image outImg = await recorder.endRecording().toImage(outW, outH);
    final ByteData? pngBytes =
        await outImg.toByteData(format: ui.ImageByteFormat.png);
    final bytes = pngBytes!.buffer.asUint8List();

    // 7) Save to file
    final file = File(savePath);
    await file.writeAsBytes(bytes, flush: true);
    debugPrint('[WhiteBG] saved -> $savePath');
    return file;
  }

  double _fitScale({
    required double srcW,
    required double srcH,
    required double dstW,
    required double dstH,
  }) {
    final sx = dstW / srcW;
    final sy = dstH / srcH;
    return sx < sy ? sx : sy; // contain
  }

  Rect hybridFaceRect(Face face, {double trimBottomPct = 0.02}) {
    // ----- Collect contour Ys (for TOP/BOTTOM) -----
    final faceContour = face.contours[FaceContourType.face];
    final contourYs = (faceContour?.points ?? const <Point<int>>[])
        .map((p) => p.y.toDouble())
        .toList();

    // Optional: trim a tiny bit of bottom outliers (neck) if you like
    double? _minY, _maxY;
    if (contourYs.isNotEmpty) {
      contourYs.sort();
      _minY = contourYs.first; // tight top
      // trimmed bottom to avoid a single dangling neck point
      final idx = (contourYs.length - 1 - (contourYs.length * trimBottomPct))
          .clamp(0, contourYs.length - 1)
          .toInt();
      _maxY = contourYs[idx].toDouble();

      print(
          '[HybridRect] TOP/BOTTOM from contour: top=$_minY, bottom=$_maxY (len=${contourYs.length})');
    }

    // ----- Collect landmark Xs (for LEFT/RIGHT) -----
    final picks = <FaceLandmarkType>[
      FaceLandmarkType.leftEye,
      FaceLandmarkType.rightEye,
      FaceLandmarkType.noseBase,
      FaceLandmarkType.leftMouth,
      FaceLandmarkType.rightMouth,
      FaceLandmarkType.leftCheek,
      FaceLandmarkType.rightCheek,
    ];
    final lmPts = <Point<int>>[];
    for (final t in picks) {
      final lm = face.landmarks[t];
      if (lm != null) lmPts.add(lm.position);
    }
    double? _minX, _maxX;
    if (lmPts.isNotEmpty) {
      final xs = lmPts.map((p) => p.x.toDouble()).toList()..sort();
      _minX = xs.first;
      _maxX = xs.last;
      print(
          '[HybridRect] LEFT/RIGHT from landmarks: left=$_minX, right=$_maxX (len=${lmPts.length})');
    }

    // ----- Fill missing sides from the other source if needed -----
    // If no contour Ys, try to derive from landmarks Ys
    if (_minY == null || _maxY == null) {
      final ys = lmPts.map((p) => p.y.toDouble()).toList()..sort();
      if (ys.isNotEmpty) {
        _minY ??= ys.first;
        _maxY ??= ys.last;
        print(
            '[HybridRect] Fallback TOP/BOTTOM from landmarks: top=$_minY, bottom=$_maxY');
      }
    }
    // If no landmark Xs, fall back to contour Xs
    if (_minX == null || _maxX == null) {
      final xsFromContour = (faceContour?.points ?? const <Point<int>>[])
          .map((p) => p.x.toDouble())
          .toList()
        ..sort();
      if (xsFromContour.isNotEmpty) {
        _minX ??= xsFromContour.first;
        _maxX ??= xsFromContour.last;
        print(
            '[HybridRect] Fallback LEFT/RIGHT from contour: left=$_minX, right=$_maxX');
      }
    }

    // ----- Final fallback to boundingBox if anything is still null -----
    if (_minX == null || _maxX == null || _minY == null || _maxY == null) {
      print('[HybridRect] Using boundingBox fallback: ${face.boundingBox}');
      return face.boundingBox;
    }

    // Sanity: ensure proper ordering
    if (_minX > _maxX) {
      final t = _minX;
      _minX = _maxX;
      _maxX = t;
    }
    if (_minY > _maxY) {
      final t = _minY;
      _minY = _maxY;
      _maxY = t;
    }

    final r = Rect.fromLTRB(_minX, _minY, _maxX, _maxY);
    print('[HybridRect] Final hybrid rect: $r');
    return r;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isCameraInitialized
          ? Stack(
              children: [
                // Camera Preview
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white24, width: 1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      child: RotatedBox(
                        quarterTurns: 4,
                        child: AspectRatio(
                          aspectRatio: 9 / 16,
                          child: CameraPreview(_controller),
                        ),
                      ),
                    ),
                  ),
                ),

                // Face Oval Overlay - Grey outside, transparent inside
                Center(
                  child: CustomPaint(
                    size: Size(MediaQuery.of(context).size.width,
                        MediaQuery.of(context).size.height),
                    painter: FaceOvalPainter(
                      ovalWidth: _ovalWidth,
                      ovalHeight: _ovalHeight,
                    ),
                  ),
                ),

                // Status bar at top
                SafeArea(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 50),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back Button
                        CircleAvatar(
                          backgroundColor: Colors.black38,
                          radius: 20,
                          child: IconButton(
                            icon: Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),

                        // Title
                        Text(
                          AppLocalizations.of(context)!.faceVerification,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Camera Switch Button
                        cameras.length > 1
                            ? CircleAvatar(
                                backgroundColor: Colors.black38,
                                radius: 20,
                                child: IconButton(
                                  icon: Icon(Icons.flip_camera_ios,
                                      color: Colors.white),
                                  onPressed: _switchCamera,
                                ),
                              )
                            : SizedBox(width: 40),
                      ],
                    ),
                  ),
                ),

                // Instructions Panel
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black87, Colors.transparent],
                      ),
                    ),
                    child: _buildInstructions(),
                  ),
                ),
              ],
            )
          : Container(
              color: Colors.black,
              child: SafeArea(
                bottom: true,
                child: Column(
                  // space between top (centered loader) and bottom (button)
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // top spacer to push the loader toward center vertically
                    const SizedBox(height: 1),

                    // Centered loader + message (keeps intrinsic size)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF00FB46)),
                            ),
                            const SizedBox(height: 16),
                             Text(
                              "${AppLocalizations.of(context)!.initializingCamera}...",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom area: Try Again button
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                await _initializeCamera(); // reinitialize the camera
                                if (mounted) setState(() {}); // refresh UI
                              } catch (e) {
                                DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.cameraRestartFailed);
                              }
                            },
                            icon:
                                const Icon(Icons.refresh, color: Colors.white),
                            label:  Text(
                              AppLocalizations.of(context)!.tryAgain,
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),

                          // keep your existing sized box using screenutil if you like
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInstructions() {
    return Column(
      children: [
        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: _isValidFace
                ? Color(0xFF00FB46).withOpacity(0.2)
                : _headMovementCompleted
                    ? Colors.blue.withOpacity(0.2)
                    : Colors.black38,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _isValidFace
                  ? Color(0xFF00FB46)
                  : _headMovementCompleted
                      ? Color(0xFF00FB46)
                      : Colors.white24,
              width: 1,
            ),
          ),
          margin: EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isValidFace
                    ? Icons.check_circle
                    : _headMovementCompleted
                        ? Icons.verified_user
                        : Icons.face,
                color: _isValidFace
                    ? Color(0xFF00FB46)
                    : _headMovementCompleted
                        ? Color(0xFF00FB46)
                        : Colors.white,
                size: 24,
              ),
              SizedBox(width: 12),
              Flexible(
                child: Text(
                  _isValidFace ? "${AppLocalizations.of(context)!.holdStill}..." : _currentInstruction,
                  style: TextStyle(
                    color: _isValidFace
                        ? Color(0xFF00FB46)
                        : _headMovementCompleted
                            ? Color(0xFF00FB46)
                            : Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        _isValidFace
            ? Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00FB46)),
                  strokeWidth: 3,
                ),
              )
            : _buildMovementIndicator(),
      ],
    );
  }

  Widget _buildMovementIndicator() {
    if (_headMovementCompleted) {
      return Icon(
        Icons.check_circle,
        size: 36,
        color: Colors.green,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isMovingLeft
                ? Colors.green.withOpacity(0.3)
                : Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_back,
            color: _isMovingLeft ? Colors.green : Colors.white70,
            size: 24,
          ),
        ),
        SizedBox(width: 20),
        Icon(
          Icons.face,
          size: 32,
          color: Colors.white70,
        ),
        SizedBox(width: 20),
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isMovingRight
                ? Colors.green.withOpacity(0.3)
                : Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_forward,
            color: _isMovingRight ? Colors.green : Colors.white70,
            size: 24,
          ),
        ),
      ],
    );
  }

  // Widget _buildInstructions() {
  //   return Column(
  //     children: [
  //       AnimatedContainer(
  //         duration: Duration(milliseconds: 300),
  //         padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  //         decoration: BoxDecoration(
  //           color: _isValidFace
  //               ? Color(0xFF00FB46).withOpacity(0.2)
  //               : Colors.black38,
  //           borderRadius: BorderRadius.circular(30),
  //           border: Border.all(
  //             color: _isValidFace ? Color(0xFF00FB46) : Colors.white24,
  //             width: 1,
  //           ),
  //         ),
  //         margin: EdgeInsets.symmetric(horizontal: 40),
  //         child: Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Icon(
  //               _isValidFace ? Icons.check_circle : Icons.face,
  //               color: _isValidFace ? Color(0xFF00FB46) : Colors.white,
  //               size: 24,
  //             ),
  //             SizedBox(width: 12),
  //             Flexible(
  //               child: Text(
  //                 _isValidFace ? "Hold still..." : "Keep your face in center",
  //                 style: TextStyle(
  //                   color: _isValidFace ? Color(0xFF00FB46) : Colors.white,
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       SizedBox(height: 20),
  //       _isValidFace
  //           ? Container(
  //         padding: EdgeInsets.all(8),
  //         decoration: BoxDecoration(
  //           color: Colors.white.withOpacity(0.1),
  //           shape: BoxShape.circle,
  //         ),
  //         child: CircularProgressIndicator(
  //           valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00FB46)),
  //           strokeWidth: 3,
  //         ),
  //       )
  //           : Icon(
  //         Icons.arrow_upward,
  //         size: 36,
  //         color: Colors.white70,
  //       ),
  //     ],
  //   );
  // }
}

// Custom painter for the face oval overlay
class FaceOvalPainter extends CustomPainter {
  final double ovalWidth;
  final double ovalHeight;

  FaceOvalPainter({
    required this.ovalWidth,
    required this.ovalHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Center point of the screen
    final center = Offset(size.width / 2, size.height / 2);

    // Create the oval path
    final ovalPath = Path()
      ..addOval(Rect.fromCenter(
        center: center,
        width: ovalWidth,
        height: ovalHeight,
      ));

    // Create a path for the entire screen
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Create a path that represents the area outside the oval
    // by subtracting the oval from the background
    final outsideOvalPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      ovalPath,
    );

    // Paint for the grey overlay outside the oval
    final outsidePaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Paint for the oval border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw the grey overlay outside the oval
    canvas.drawPath(outsideOvalPath, outsidePaint);

    // Draw the white oval border
    canvas.drawPath(ovalPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
