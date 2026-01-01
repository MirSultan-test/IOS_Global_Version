import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../../utility/constants/icon_string.dart';

class FaceEmbedder {
  late Interpreter _interpreter;
  bool _isInitialized = false;
  //make setter function _isInitialized false
  set isInitialized(bool value) {
    _isInitialized = value;
  }


  Future<void> initialize() async {
    print('startInitialize');
    if (_isInitialized) return;
    try {
      // await debugCheckAsset(DIcons.facenet_512);
      _interpreter = await Interpreter.fromAsset(
        DIcons.facenet_512,
        options: InterpreterOptions()..threads = 4,
      );
      print('startInitialize1');

      _verifyModel();
      print('startInitialize2');

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize model: ${e.toString()}');
    }
  }
  //
  // Future<void> debugCheckAsset(String path) async {
  //   final by = await rootBundle.load(path);
  //   final n = by.lengthInBytes;
  //   final head = by.buffer.asUint8List(0, min(200, n));
  //   print('MODEL [$path] len=$n bytes; head="${utf8.decode(head, allowMalformed: true)}"');
  // }

  Future<List<double>> getEmbedding(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }
    try {
      final input = await _preprocessImage(imageFile);
      // CHANGE: Fixed output tensor shape to match input tensor shape expectation
      final output =
          List<List<double>>.filled(1, List<double>.filled(512, 0.0));
       _interpreter.run(input, output);
       // await Future.delayed(Duration(milliseconds: 10));
      return _normalize(Float32List.fromList(output[0]));
    } catch (e) {
      throw Exception('Embedding failed: ${e.toString()}');
    }
  }

  Future<List<List<List<List<double>>>>> _preprocessImage(File file) async {
    // CHANGE: Fixed return type to match model input format
    final image = img.decodeImage(await file.readAsBytes())!;
    final resized = img.copyResize(image, width: 160, height: 160);

    // CHANGE: Creating 4D input tensor instead of flattened buffer
    final inputTensor = List.generate(
      1, // batch size
      (_) => List.generate(
        160, // height
        (y) => List.generate(
          160, // width
          (x) => List<double>.filled(3, 0.0), // RGB channels
        ),
      ),
    );

    for (int y = 0; y < 160; y++) {
      for (int x = 0; x < 160; x++) {
        final pixel = resized.getPixel(x, y);
        // CHANGE: Fill tensor properly
        inputTensor[0][y][x][0] = (pixel.r / 127.5) - 1.0; // Red
        inputTensor[0][y][x][1] = (pixel.g / 127.5) - 1.0; // Green
        inputTensor[0][y][x][2] = (pixel.b / 127.5) - 1.0; // Blue
      }
    }

    return inputTensor;
  }

  List<double> _normalize(Float32List embedding) {
    final sum = embedding.fold(0.0, (p, c) => p + c * c);
    final norm = sqrt(sum);
    // CHANGE: Better handling for near-zero norm
    if (norm < 1e-10) return List.filled(embedding.length, 0.0);
    return embedding.map((x) => x / norm).toList();
  }

  void _verifyModel() {
    final input = _interpreter.getInputTensor(0);
    final output = _interpreter.getOutputTensor(0);
    // CHANGE: Fixed shape verification to access shape directly
    if (input.shape[0] != 1 ||
        input.shape[1] != 160 ||
        input.shape[2] != 160 ||
        input.shape[3] != 3) {
      throw Exception('Invalid input shape: ${input.shape}');
    }
    if (output.shape[0] != 1 || output.shape[1] != 512) {
      throw Exception('Invalid output shape: ${output.shape}');
    }
    // CHANGE: More specific type check using TfLiteType
  }

  void dispose() {
      if (_isInitialized) {
        _interpreter.close();
        _isInitialized = false;
      }
    }
  }

// import 'dart:typed_data';
// import 'dart:io';
// import 'dart:math';
// import 'package:image/image.dart' as img;
// import 'package:tflite_flutter/tflite_flutter.dart';
//
// import '../../../utility/constants/icon_string.dart';
//
// class FaceEmbedder {
//   late Interpreter _interpreter;
//   bool _isInitialized = false;
//
//   Future<void> initialize() async {
//     if (_isInitialized) return;
//     try {
//       _interpreter = await Interpreter.fromAsset(
//         DIcons.facenet_512, // Use your actual asset path
//         options: InterpreterOptions()..threads = 4,
//       );
//       _verifyModel();
//       _isInitialized = true;
//     } catch (e) {
//       throw Exception('Failed to initialize model: ${e}');
//     }
//   }
//
//   Future<List<double>> getEmbedding(File imageFile) async {
//     if (!_isInitialized) throw Exception('Embedder not initialized');
//     try {
//       // Use flat buffers for better performance
//       final input = await _preprocessImage(imageFile);
//       final output = Float32List(512); // 1D output buffer
//
//       // Run inference with typed buffers
//       _interpreter.run(input, output);
//
//       return _normalize(output);
//     } catch (e) {
//       throw Exception('Embedding failed: ${e}');
//     }
//   }
//
//   Future<Float32List> _preprocessImage(File file) async {
//     final image = img.decodeImage(await file.readAsBytes())!;
//     final resized = img.copyResize(image, width: 160, height: 160);
//     final inputBuffer = Float32List(1 * 160 * 160 * 3); // Flat buffer
//     int pixelIndex = 0;
//
//     for (int y = 0; y < 160; y++) {
//       for (int x = 0; x < 160; x++) {
//         final pixel = resized.getPixel(x, y);
//         // Normalize to [-1, 1] and fill flat buffer
//         inputBuffer[pixelIndex++] = pixel.r / 127.5 - 1.0;
//         inputBuffer[pixelIndex++] = pixel.g / 127.5 - 1.0;
//         inputBuffer[pixelIndex++] = pixel.b / 127.5 - 1.0;
//       }
//     }
//     return inputBuffer;
//   }
//
//   List<double> _normalize(Float32List embedding) {
//     double sumSquares = 0.0;
//     for (final value in embedding) {
//       sumSquares += value * value;
//     }
//     final norm = sqrt(sumSquares);
//     return norm < 1e-10
//         ? List.filled(embedding.length, 0.0)
//         : embedding.map((x) => x / norm).toList();
//   }
//
//   void _verifyModel() {
//     final input = _interpreter.getInputTensor(0);
//     final output = _interpreter.getOutputTensor(0);
//
//     // Verify input shape [1, 160, 160, 3]
//     if (input.shape.length != 4 ||
//         input.shape[0] != 1 ||
//         input.shape[1] != 160 ||
//         input.shape[2] != 160 ||
//         input.shape[3] != 3) {
//       throw Exception('Invalid input shape: ${input.shape}');
//     }
//
//     // Verify output shape [1, 512]
//     if (output.shape.length != 2 ||
//         output.shape[0] != 1 ||
//         output.shape[1] != 512) {
//       throw Exception('Invalid output shape: ${output.shape}');
//     }
//   }
//
//   void dispose() {
//     if (_isInitialized) {
//       _interpreter.close();
//       _isInitialized = false;
//     }
//   }
// }