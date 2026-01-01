import 'dart:io';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:com.grozziie.printer/attendance_machine/scan_function/result.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image/image.dart' as img;
import 'dart:ui' as ui;
import '../../common_function/style/crop_image_screen/image_crop.dart';
import '../../features/document_print/isolated/dart_isolated.dart';

class CameraView extends StatefulWidget {
  CameraView(
      {Key? key,
        required this.customPaint,
        required this.onImage,
        required this.empID,
        required this.date,
        this.onCameraFeedReady,
        this.onDetectorViewModeChanged,
        this.onCameraLensDirectionChanged,
        this.initialCameraLensDirection = CameraLensDirection.back})
      : super(key: key);

  final CustomPaint? customPaint;
  final Function(InputImage inputImage) onImage;
  final VoidCallback? onCameraFeedReady;
  final VoidCallback? onDetectorViewModeChanged;
  final Function(CameraLensDirection direction)? onCameraLensDirectionChanged;
  final CameraLensDirection initialCameraLensDirection;
  final int empID;
  final String date;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  static List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _cameraIndex = -1;
  double _minAvailableExposureOffset = 0.0;
  double _maxAvailableExposureOffset = 0.0;
  double _currentExposureOffset = 0.0;
  bool _changingCameraLens = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() async {
    if (_cameras.isEmpty) {
      _cameras = await availableCameras();
    }
    // Ensure to use the correct index for the initial camera direction
    _cameraIndex = _cameras.indexWhere((camera) => camera.lensDirection == widget.initialCameraLensDirection);
    if (_cameraIndex == -1 && _cameras.isNotEmpty) {
      _cameraIndex = 0; // Default to first camera if no matching lens direction is found
    }
    if (_cameraIndex != -1) {
      await _startLiveFeed();
    }
  }

  @override
  void dispose() {
    _stopLiveFeed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _liveFeedBody());
  }

  Widget _liveFeedBody() {
    if (_cameras.isEmpty) return Container();
    if (_controller == null) return Container();
    if (_controller?.value.isInitialized == false) return Container();
    return Container(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Center(
            child: _changingCameraLens
                ? Center(
              child: Text(AppLocalizations.of(context)!.changingCameraLens),
            )
                : CameraPreview(
              _controller!,
              child: widget.customPaint,
            ),
          ),
          _backButton(),
          _switchLiveCameraToggle(),
          _exposureControl(),
          _captureButton(),
        ],
      ),
    );
  }

  Widget _backButton() => Positioned(
    top: 40,
    left: 8,
    child: SizedBox(
      height: 50.0,
      width: 50.0,
      child: FloatingActionButton(
        heroTag: Object(),
        onPressed: () => Navigator.of(context).pop(),
        backgroundColor: Colors.black54,
        child: const Icon(
          Icons.arrow_back_ios_outlined,
          size: 20,
        ),
      ),
    ),
  );

  Widget _switchLiveCameraToggle() => Positioned(
    bottom: 8,
    right: 8,
    child: SizedBox(
      height: 50.0,
      width: 50.0,
      child: FloatingActionButton(
        heroTag: Object(),
        onPressed: _switchLiveCamera,
        backgroundColor: Colors.black54,
        child: Icon(
          Platform.isIOS ? Icons.flip_camera_ios_outlined : Icons.flip_camera_android_outlined,
          size: 25,
        ),
      ),
    ),
  );

  Widget _exposureControl() => Positioned(
    top: 40,
    right: 8,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 250,
      ),
      child: Column(children: [
        Container(
          width: 55,
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                '${_currentExposureOffset.toStringAsFixed(1)}x',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: SizedBox(
              height: 30,
              child: Slider(
                value: _currentExposureOffset,
                min: _minAvailableExposureOffset,
                max: _maxAvailableExposureOffset,
                activeColor: Colors.white,
                inactiveColor: Colors.white30,
                onChanged: (value) async {
                  setState(() {
                    _currentExposureOffset = value;
                  });
                  await _controller?.setExposureOffset(value);
                },
              ),
            ),
          ),
        )
      ]),
    ),
  );

  Widget _captureButton() => Positioned(
    bottom: 16,
    left: 0,
    right: 0,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 80.0,
        width: 80.0,
        child: FloatingActionButton(
          heroTag: 'captureButton',
          onPressed: _captureImage,
          backgroundColor: Colors.white,
          child: const Icon(
            Icons.camera_alt,
            size: 40,
            color: Colors.black,
          ),
        ),
      ),
    ),
  );

  Future _startLiveFeed() async {
    final camera = _cameras[_cameraIndex];
    _controller = CameraController(
      camera,
      ResolutionPreset.ultraHigh,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
    );
    _controller?.setFlashMode(FlashMode.off);

    _controller?.initialize().then((_) {
      if (!mounted) {
        return;
      }
      _currentExposureOffset = 0.0;
      _controller?.getMinExposureOffset().then((value) {
        _minAvailableExposureOffset = value;
      });
      _controller?.getMaxExposureOffset().then((value) {
        _maxAvailableExposureOffset = value;
      });
      _controller?.startImageStream(_processCameraImage).then((value) {
        if (widget.onCameraFeedReady != null) {
          widget.onCameraFeedReady!();
        }
        if (widget.onCameraLensDirectionChanged != null) {
          widget.onCameraLensDirectionChanged!(camera.lensDirection);
        }
      });
      setState(() {});
    });
  }

  Future _stopLiveFeed() async {
    await _controller?.stopImageStream();
    await _controller?.dispose();
    _controller = null;
  }

  Future _switchLiveCamera() async {
    setState(() => _changingCameraLens = true);
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;

    await _stopLiveFeed();
    await _startLiveFeed();
    setState(() => _changingCameraLens = false);
  }

  void _processCameraImage(CameraImage image) {
    final inputImage = _inputImageFromCameraImage(image);
    if (inputImage == null) return;
    widget.onImage(inputImage);
  }

  final _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_controller == null) return null;

    final camera = _cameras[_cameraIndex];
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[_controller!.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      _controller?.setFlashMode(FlashMode.off);
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation = (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) return null;

    if (image.planes.length != 1) return null;
    final plane = image.planes.first;

    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
    ;
  }

  Future<void> _captureImage() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        return;
      }

      final XFile imageFile = await _controller!.takePicture();

      _pauseCameraPreview();

      isLoading = true;
      setState(() {});

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 20),
                  Text(AppLocalizations.of(context)!.converting),
                ],
              ),
            ),
          );
        },
      );

      final File file = File(imageFile.path);
      final Uint8List bytes = await file.readAsBytes();

      if (bytes != null) {
        /// get Actual width and height
        final uiImage = await decodeImageFromList(bytes);
        //final byteData = await uiImage.toByteData(format: ImageByteFormat.rawRgba);
        //final rawBytes = byteData!.buffer;

        /*
        /// isolate function
        final receivePort = ReceivePort();
        await Isolate.spawn(
          resizeImageInIsolate,
          {
            'imageData': bytes,
            'width': uiImage.width,
            'height': uiImage.height,
            'sendPort': receivePort.sendPort,
          },
        );

        // Listen for the result from the isolate
        final resizedImage = await receivePort.first as Uint8List;*/

        final resizedImage = await processResizeImage(pdfPage: bytes, width: uiImage.width, height: uiImage.height);

        isLoading = false;
        setState(() {});
        Navigator.pop(context);
        _resumeCameraPreview();
        print('resizedImage: $resizedImage');

        //await _navigateToCropper(resizedImage!);

        final cropModel = await openCropScreen(context: context, imageBytes: resizedImage);

        if (cropModel != null) {
          final croppedImageBytes = cropModel.image;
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
    } catch (e) {
      print('Error capturing image: $e');
    }
  }

  Future<void> _pauseCameraPreview() async {
    if (_controller != null && _controller!.value.isInitialized) {
      await _controller!.pausePreview();
    }
  }

  Future<void> _resumeCameraPreview() async {
    if (_controller != null && _controller!.value.isInitialized) {
      await _controller!.resumePreview();
    }
  }

  Future<void> _navigateToCropper(Uint8List capturedImageBytes) async {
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

  Future<String> _saveCapturedImage(Uint8List capturedImageBytes) async {
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/captured_image.png').create();
    await file.writeAsBytes(capturedImageBytes);
    return file.path;
  }
}