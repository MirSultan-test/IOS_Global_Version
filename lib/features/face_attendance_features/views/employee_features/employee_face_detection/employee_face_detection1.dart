import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';

class EmployeeFaceDetection1 extends StatefulWidget {
  final int fontorback;
  EmployeeFaceDetection1({Key? key, required this.fontorback}) : super(key: key);

  @override
  _EmployeeFaceDetection1State createState() => _EmployeeFaceDetection1State();
}

class _EmployeeFaceDetection1State extends State<EmployeeFaceDetection1> {
  List<Face> _faces = [];
  late CameraController _controller;
  late FaceDetector _faceDetector;
  bool _isValidFace = false;
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  bool _isStreaming = false;
  bool _headMovementStarted = false;
  bool _headMovementCompleted = false;
  bool _isMovingLeft = false;
  bool _isMovingRight = false;
  double _initialHeadAngle = 0.0;
  int _movementSteps = 0;
  String _currentInstruction = "Turn your head slightly left";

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
        minFaceSize: 0.9,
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
      showToast("Camera permission permanently denied. Opening settings...");
      await openAppSettings();
    } else {
      showToast("Camera permission denied.");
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

    // Toggle between front and back camera
    _currentLensDirection = _currentLensDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;

    await _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      if (_cameras.isEmpty) {
        showToast("No cameras available");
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
    _validationwidthSize = previewWidth * 0.8 * scaleX;
    _validationheightSize = previewHeight * 0.7 * scaleY;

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
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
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
    final isFrontal = (face.headEulerAngleY?.abs() ?? 90) < 12 &&
        (face.headEulerAngleX?.abs() ?? 90) < 12;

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
      _isValidFace = isFaceInside && isFrontal && eyesOpen &&_headMovementCompleted;
    });

    if (_isValidFace && !_isCapturing) {
      // Wait for face to be stable before capturing
      Future.delayed(const Duration(seconds: 2), _captureValidImage);
    }
  }

  void _processHeadMovement(Face face) {
    print('process head movement');
    final headAngleY = face.headEulerAngleY ?? 0.0;

    if (!_headMovementStarted) {
      // Initialize head movement detection
      _initialHeadAngle = headAngleY;
      _headMovementStarted = true;
      setState(() {
        _currentInstruction = "Turn your head slightly left";
      });
      return;
    }

    // Calculate angle difference from initial position
    final angleDifference = headAngleY - _initialHeadAngle;

    switch (_movementSteps) {
      case 0: // Waiting for left movement
        if (angleDifference < -8) { // Head turned left
          _movementSteps = 1;
          setState(() {
            _isMovingLeft = true;
            _currentInstruction = "Good! Now turn slightly right";
          });
        }
        break;

      case 1: // Waiting for right movement
        if (angleDifference > 8) { // Head turned right
          _movementSteps = 2;
          setState(() {
            _isMovingRight = true;
            _currentInstruction = "Perfect! Now look straight";
          });
        }
        break;

      case 2: // Waiting for center position
        if (angleDifference.abs() < 10) { // Head back to center
          setState(() {
            _headMovementCompleted = true;
            _currentInstruction = "Liveness verified! Hold still...";
          });
        }
        break;
    }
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
      final image = await _controller.takePicture();

      // Process the image
      final croppedFace = await cropFace(File(image.path));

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

  Future<File?> cropFace(File imgFile) async {
    try {
      final inputImage = InputImage.fromFile(imgFile);
      final faceDetector = GoogleMlKit.vision.faceDetector(
        FaceDetectorOptions(
          enableContours: true,
          enableClassification: true,
          enableLandmarks: true,
          enableTracking: true,
          minFaceSize: 0.9,
          performanceMode: FaceDetectorMode.accurate,
        ),
      );

      final faces = await faceDetector.processImage(inputImage);
      await faceDetector.close();

      if (faces.isEmpty) {
        return null;
      }

      // Load image into a processable format
      final imageBytes = await imgFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        return null;
      }

      // Get first detected face bounds
      final face = faces.first;
      final rect = face.boundingBox;

      if (rect.width <= 0 || rect.height <= 0) {
        return null;
      }

      // Add padding to the face rectangle (20% of face size)
      final padding = rect.width * 0.2;
      final expandedRect = Rect.fromLTRB(
        rect.left - padding,
        rect.top - padding,
        rect.right + padding,
        rect.bottom + padding,
      );

      // Ensure cropping dimensions do not exceed image size
      int x = expandedRect.left.toInt().clamp(0, image.width - 1);
      int y = expandedRect.top.toInt().clamp(0, image.height - 1);
      int width = expandedRect.width.toInt().clamp(1, image.width - x);
      int height = expandedRect.height.toInt().clamp(1, image.height - y);

      // Crop the face
      final croppedFace = img.copyCrop(
        image,
        x: x,
        y: y,
        width: width,
        height: height,
      );

      // Resize to 160x160 for compatibility with FaceEmbedder
      final resizedFace = img.copyResize(croppedFace, width: 160, height: 160);

      // Convert back to File
      final croppedFile = File(imgFile.path.replaceFirst('.jpg', '_face.jpg'));
      await croppedFile.writeAsBytes(img.encodeJpg(resizedFace));

      return croppedFile;
    } catch (e) {
      debugPrint("Error cropping face: $e");
      return null;
    }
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
                : _headMovementCompleted
                ? Colors.blue.withOpacity(0.2)
                : Colors.black38,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _isValidFace
                  ? Color(0xFF00FB46)
                  : _headMovementCompleted
                  ? Colors.blue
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
                    ? Colors.blue
                    : Colors.white,
                size: 24,
              ),
              SizedBox(width: 12),
              Flexible(
                child: Text(
                  _isValidFace
                      ? "Hold still..."
                      : _currentInstruction,
                  style: TextStyle(
                    color: _isValidFace
                        ? Color(0xFF00FB46)
                        : _headMovementCompleted
                        ? Colors.blue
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
        color: Colors.blue,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isMovingLeft ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.1),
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
            color: _isMovingRight ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.1),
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



}
