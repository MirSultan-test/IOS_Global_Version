import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:camera/camera.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class EmployeeFaceDetection extends StatefulWidget {
  final int fontorback;
  EmployeeFaceDetection({Key? key, required this.fontorback}) : super(key: key);

  @override
  _EmployeeFaceDetectionState createState() => _EmployeeFaceDetectionState();
}

class _EmployeeFaceDetectionState extends State<EmployeeFaceDetection> {
  List<Face> _faces = [];
  late CameraController _controller;
  late FaceDetector _faceDetector;
  bool _isValidFace = false;
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  bool _isStreaming = false;

  // Camera selection
  List<CameraDescription> _cameras = [];
  CameraLensDirection _currentLensDirection = CameraLensDirection.front;

  // Initialize validation rectangle with a default value
  double _validationSize = 512;
  late double _validationwidthSize;
  late double _validationheightSize;
  double sx = 0, sy = 0;

  // Fix: Initialize _validationRect with a default value to avoid late initialization error
  Rect _validationRect = Rect.zero;

  InputImageRotation? tempRotation ;

  @override
  void initState() {
    super.initState();
    _currentLensDirection = (widget.fontorback == 0)
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    _requestCameraPermission();
  }

  @override
  void dispose() {
    try {
      // First stop the stream if running (with a non-awaited call)
      if (_controller.value.isInitialized && _isStreaming) {
        _controller.stopImageStream().then((_) {
          debugPrint('Camera stream stopped in dispose');
        }).catchError((error) {
          debugPrint('Error stopping camera stream in dispose: $error');
        });
        // Update flag immediately regardless of async result
        _isStreaming = false;
      }

      // Then dispose the controller
      if (_controller.value.isInitialized) {
        _controller.dispose();
      }

      // Close the detector
      _faceDetector.close();
    } catch (e) {
      debugPrint("Error during dispose: $e");
    }
    super.dispose();
  }

  void _initializeDetector() {
    _faceDetector = GoogleMlKit.vision.faceDetector(
      FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableContours: true,
        enableLandmarks: true,
        enableClassification: true,
        enableTracking: true,
        minFaceSize: 0.5,
      ),
    );
  }

  void showToast(String msg) {
    Fluttertoast.showToast(msg: msg);
  }

  Future<void> _startCameraStream() async {
    if (!mounted || !_controller.value.isInitialized) return;

    if (_isStreaming) {
      // Already streaming, no need to start again
      return;
    }

    try {
      await _controller.startImageStream(_processCameraImage);
      setState(() => _isStreaming = true);
      debugPrint('Camera stream started');
    } catch (e) {
      debugPrint("Error starting camera stream: $e");
      // Handle the error gracefully
      setState(() => _isStreaming = false);
    }
  }

// 2. Add a method to safely stop camera streaming
  Future<void> _stopCameraStream() async {
    if (!mounted || !_controller.value.isInitialized) return;

    if (!_isStreaming) {
      // Already stopped, no need to stop again
      return;
    }

    try {
      await _controller.stopImageStream();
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
      showToast("${AppLocalizations.of(context)?.cameraPermissionPermanentlyDenied}...");
      await openAppSettings();
    } else {
      showToast("${AppLocalizations.of(context)?.cameraPermissionDenied}.");
    }
  }

  Future<void> _loadCameras() async {
    try {
      _cameras = await availableCameras();
      await _initializeCamera();
    } catch (e) {
      debugPrint("Error loading cameras: $e");
    }
  }

  // 6. In the _switchCamera method, replace the current stream handling with:
  Future<void> _switchCamera() async {
    if (_cameras.isEmpty) return;

    setState(() {
      _isCameraInitialized = false;
      _isValidFace = false;
    });

    // Dispose of existing camera controller
    await _stopCameraStream();
    await _controller.dispose();

    await Future.delayed(Duration(seconds: 1));
    // Toggle between front and back camera
    _currentLensDirection = _currentLensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;

    await _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      if (_cameras.isEmpty) {
        showToast("${AppLocalizations.of(context)?.noCamerasAvailable}");
        return;
      }

      // Find the requested camera direction
      final selectedCamera = _cameras.firstWhere(
            (camera) => camera.lensDirection == _currentLensDirection,
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      await _controller.initialize();
      if (!mounted) return;

      _initializeDetector();

      setState(() {
        _isCameraInitialized = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _calculateValidationRect();
        _startCameraStream();
      });
    } catch (e) {
      debugPrint("Error initializing camera: $e");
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
    // Set validation rectangle dynamically
    _validationwidthSize = previewWidth * 0.7 * scaleX;
    _validationheightSize = previewHeight * 0.6 * scaleY;

    // Update the validation rectangle
    setState(() {
      _validationRect = Rect.fromCenter(
        center: Offset(screenWidth / 2, screenHeight / 2),
        width: _validationwidthSize,
        height: _validationheightSize,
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
    print('cameraImage:$image');
    setState(() {
      _isProcessing = true;
    });

    try {
      final inputImage = _getInputImage(image);
      print("inputImage : $inputImage");

      final faces = await _faceDetector.processImage(inputImage);
      print("faces : $faces");
      if (!mounted) return;
      setState(() {
        _faces = faces;
      });

      if (faces.isNotEmpty) {
        print("found face");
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
    // print("image : ${image.format.group}");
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

  /// Determines the correct InputImageFormat based on platform and camera image format.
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
    // final isFrontal = (face.headEulerAngleY?.abs() ?? 90) < 20 &&
    //     (face.headEulerAngleX?.abs() ?? 90) < 20;
    final isFrontal = isFrontalFace(face);

    print("isFrontal : $isFrontal");

    // Check if eyes are open
    // final eyesOpen = (face.leftEyeOpenProbability ?? 0) > 0.1 &&
    //     (face.rightEyeOpenProbability ?? 0) > 0.1;
    // print("eyesOpen : $eyesOpen");
    final eyesOpen = true;

    setState(() {
      _isValidFace = isFaceInside && isFrontal && eyesOpen;
    });

    if (_isValidFace && !_isCapturing) {
      // Wait for face to be stable before capturing
      Future.delayed(const Duration(seconds: 2), _captureValidImage);
    }
  }

  bool isFrontalFace(Face face, {
    double maxYawDeg = 12,   // left-right
    double maxPitchDeg = 12, // up-down
    double maxRollDeg = 10,  // tilt
  }) {
    final yaw   = face.headEulerAngleY;
    final pitch = face.headEulerAngleX;
    final roll  = face.headEulerAngleZ;

    // If any angle is missing, treat as not frontal
    if (yaw == null || pitch == null || roll == null) return false;

    return yaw.abs() <= maxYawDeg &&
        pitch.abs() <= maxPitchDeg &&
        roll.abs() <= maxRollDeg;
  }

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
      await Future.delayed(const Duration(milliseconds: 200));

      // Take the picture
      final XFile image = await _controller.takePicture();
      print('capturingEnd');

      File? imageFile;

      if (Platform.isAndroid) {
        imageFile = File(image.path);
      } else if (Platform.isIOS) {
        // On iOS, image.path might point to a temporary directory. Copy it to a new location if needed.
        final Directory tempDir = await getTemporaryDirectory();
        final String newPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageFile = await File(image.path).copy(newPath);
        // Navigator.pop(context, imageFile);
        // return;
      }
      print('Image file path: ${imageFile?.path}');

      // Process the image
      final croppedFace = await cropFace(imageFile!);
      print('cropped Face ${croppedFace?.path ?? "no path"}');

      // Return the result
      if (mounted) {
        Navigator.pop(context, croppedFace);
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



  //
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
      print('inputImage : ${inputImage!.bytes} ${inputImage!.filePath} ${inputImage!.type} ${inputImage!.metadata}');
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

      print('Face cropped. Cropped size: ${croppedFace.width}x${croppedFace.height}');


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

      final outFile = await saveWithWhiteBackground(
        srcBytes: await File(croppedPath).readAsBytes(), // your cropped face bytes
        outW: 160,
        outH: 160,
        savePath: croppedPath.replaceAll(RegExp(r'\.\w+$'), '_white.png'),
      );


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

  Future<File> saveWithWhiteBackground({
    required Uint8List srcBytes,
    required int outW,
    required int outH,
    required String savePath,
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
    final paintWhite = Paint()..color = Colors.transparent;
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

    final srcRect = Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble());
    final dstRect = Rect.fromLTWH(dx, dy, drawW, drawH);

    // 5) Draw source into destination rect
    canvas.drawImageRect(src, srcRect, dstRect, Paint());

    // 6) Finalize picture → ui.Image → PNG bytes
    final ui.Image outImg = await recorder.endRecording().toImage(outW, outH);
    final ByteData? pngBytes = await outImg.toByteData(format: ui.ImageByteFormat.png);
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
      final idx = (contourYs.length - 1 - (contourYs.length * trimBottomPct)).clamp(0, contourYs.length - 1).toInt();
      _maxY = contourYs[idx].toDouble();

      print('[HybridRect] TOP/BOTTOM from contour: top=$_minY, bottom=$_maxY (len=${contourYs.length})');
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
      print('[HybridRect] LEFT/RIGHT from landmarks: left=$_minX, right=$_maxX (len=${lmPts.length})');
    }

    // ----- Fill missing sides from the other source if needed -----
    // If no contour Ys, try to derive from landmarks Ys
    if (_minY == null || _maxY == null) {
      final ys = lmPts.map((p) => p.y.toDouble()).toList()..sort();
      if (ys.isNotEmpty) {
        _minY ??= ys.first;
        _maxY ??= ys.last;
        print('[HybridRect] Fallback TOP/BOTTOM from landmarks: top=$_minY, bottom=$_maxY');
      }
    }
    // If no landmark Xs, fall back to contour Xs
    if (_minX == null || _maxX == null) {
      final xsFromContour = (faceContour?.points ?? const <Point<int>>[])
          .map((p) => p.x.toDouble()).toList()..sort();
      if (xsFromContour.isNotEmpty) {
        _minX ??= xsFromContour.first;
        _maxX ??= xsFromContour.last;
        print('[HybridRect] Fallback LEFT/RIGHT from contour: left=$_minX, right=$_maxX');
      }
    }

    // ----- Final fallback to boundingBox if anything is still null -----
    if (_minX == null || _maxX == null || _minY == null || _maxY == null) {
      print('[HybridRect] Using boundingBox fallback: ${face.boundingBox}');
      return face.boundingBox;
    }

    // Sanity: ensure proper ordering
    if (_minX > _maxX) { final t = _minX; _minX = _maxX; _maxX = t; }
    if (_minY > _maxY) { final t = _minY; _minY = _maxY; _maxY = t; }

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
              // margin: EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                // borderRadius: BorderRadius.circular(12),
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

          // Face Detection Overlays
          ..._faces.map((face) {
            final rect = face.boundingBox;
            final scaledLeft = rect.left * sx;
            final scaledTop = rect.top * sy;
            final scaledWidth = rect.width * sx * 0.7;
            final scaledHeight = rect.height * sy * 0.9;

            return Positioned(
              left: scaledLeft + (scaledLeft * 0.5),
              top: scaledTop,
              child: DottedBorder(
                color: Colors.transparent,
                borderType: BorderType.Oval,
                strokeWidth: 2.5.sp,
                dashPattern: [6, 3],
                child: Container(
                  width: scaledWidth,
                  height: scaledHeight,
                ),
              ),
            );
          }).toList(),

          // Validation Rectangle (can be invisible but functional)
          Center(
            child: Container(
              width: _validationRect.width,
              height: _validationRect.height,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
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
                    "Face Verification",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Camera Switch Button
                  _cameras.length > 1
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

          // Face Guide Overlay
          Center(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isValidFace
                      ? Colors.transparent
                      : Colors.transparent,
                  width: 2,
                  style: BorderStyle.solid,
                ),
                shape: BoxShape.circle,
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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor:
                AlwaysStoppedAnimation<Color>(Color(0xFF00FB46)),
              ),
              SizedBox(height: 16),
              Text(
                "Initializing camera...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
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
                : Colors.black38,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _isValidFace ? Color(0xFF00FB46) : Colors.white24,
              width: 1,
            ),
          ),
          margin: EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isValidFace ? Icons.check_circle : Icons.face,
                color: _isValidFace ? Color(0xFF00FB46) : Colors.white,
                size: 24,
              ),
              SizedBox(width: 12),
              Flexible(
                child: Text(
                  _isValidFace ? "Hold still..." : "Keep your face in center",
                  style: TextStyle(
                    color: _isValidFace ? Color(0xFF00FB46) : Colors.white,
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
            : Icon(
          Icons.arrow_upward,
          size: 36,
          color: Colors.white70,
        ),
      ],
    );
  }
}
