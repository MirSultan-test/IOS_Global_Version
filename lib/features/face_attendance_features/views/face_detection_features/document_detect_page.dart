// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
//
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart';
//
// class StepByStepImagePage extends StatefulWidget {
//   @override
//   _StepByStepImagePageState createState() => _StepByStepImagePageState();
// }
//
// class _StepByStepImagePageState extends State<StepByStepImagePage> {
//   File? _originalImage;
//   List<File> _steps = [];
//   int _currentIndex = 0;
//   Timer? _timer;
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }
//
//   Future<void> _pickImage() async {
//     final pickedFile =
//         await ImagePicker().pickImage(source: ImageSource.gallery);
//     if (pickedFile == null) return;
//
//     setState(() {
//       _originalImage = File(pickedFile.path);
//       _steps.clear();
//       _currentIndex = 0;
//     });
//
//     await _processImage(File(pickedFile.path));
//   }
//
//   Future<void> _processImage(File imageFile) async {
//     final img = cv.imread(imageFile.path, flags: cv.IMREAD_COLOR);
//
//     // Step 1: Original
//     _steps.add(imageFile);
//
//     // Step 2: Grayscale
//     final gray = cv.cvtColor(img, cv.COLOR_BGR2GRAY);
//     final grayFile = await _saveMatToFile(gray, "step_gray");
//     _steps.add(grayFile);
//
//     // Step 3: Gaussian Blur
//     final blurred = cv.gaussianBlur(gray, (5, 5), 0);
//     final blurFile = await _saveMatToFile(blurred, "step_blur");
//     _steps.add(blurFile);
//
//     // Step 4: Canny Edge Detection
//     final edges = cv.canny(blurred, 50, 150);
//     final edgeFile = await _saveMatToFile(edges, "step_canny");
//     _steps.add(edgeFile);
//
//     // Step 5: Find Contours
//     final (contours, hierarchy) = cv.findContours(edges, cv.RETR_EXTERNAL, cv.CHAIN_APPROX_SIMPLE);
//     print('Contours found: ${contours.length}');
//
//     double maxArea = 0;
//     List<cv.Point>? biggestQuad;
//
//     for (int i = 0; i < contours.length; i++) {
//       final contour = contours[i];
//       final peri = cv.arcLength(contour, true);
//       final approx = cv.approxPolyDP(contour, 0.02 * peri, true);
//
//       if (approx.length == 4) {
//         final area = cv.contourArea(approx);
//         if (area > maxArea) {
//           maxArea = area;
//           biggestQuad = vecPointToList(approx);
//         }
//       }
//     }
//
//     // Draw the largest quadrilateral on the original image
//     if (biggestQuad != null) {
//       print('Largest quadrilateral points:');
//       for (int i = 0; i < biggestQuad.length; i++) {
//         final pt = biggestQuad[i];
//         print('Point $i: (${pt.x}, ${pt.y})');
//       }
//
//       for (int i = 0; i < biggestQuad.length; i++) {
//         final pt1 = biggestQuad[i];
//         final pt2 = biggestQuad[(i + 1) % biggestQuad.length];
//         cv.line(img, pt1, pt2, cv.Scalar(0, 255, 0), thickness: 3); // Green lines, thicker for visibility
//       }
//     } else {
//       print('No quadrilateral found.');
//     }
//
//     // Step 6: Save final image with quadrilateral drawn
//     final lineFile = await _saveMatToFile(img, "step_lines");
//     _steps.add(lineFile);
//
//     setState(() {});
//   }
//
//   List<cv.Point> vecPointToList(cv.VecPoint vec) {
//     final list = <cv.Point>[];
//     for (int i = 0; i < vec.length; i++) {
//       list.add(vec[i]);
//     }
//     return list;
//   }
//
//
//
//
//   Future<File> _saveMatToFile(cv.Mat mat, String name) async {
//     final tempDir = await getTemporaryDirectory();
//     final path = join(tempDir.path, "$name.png");
//     await cv.imwrite(path, mat);
//     return File(path);
//   }
//
// //   Future<void> _processImage(File imageFile) async {
// //     final img = cv.imread(imageFile.path, flags: cv.IMREAD_COLOR);
// //
// //     // Step 1: Original
// //     _steps.add(imageFile);
// //
// //     // Step 2: Grayscale
// //     final gray = cv.cvtColor(img, cv.COLOR_BGR2GRAY);
// //     final grayFile = await _saveMatToFile(gray, "step_gray");
// //     _steps.add(grayFile);
// //
// //     // Step 3: Gaussian Blur
// //     final blurred = cv.gaussianBlur(gray, (5, 5), 0);
// //     final blurFile = await _saveMatToFile(blurred, "step_blur");
// //     _steps.add(blurFile);
// //
// //     // Step 4: Canny Edge Detection
// //     final edges = cv.canny(blurred, 50, 150);
// //     final edgeFile = await _saveMatToFile(edges, "step_canny");
// //     _steps.add(edgeFile);
// //
// //     // Step 5: Hough Line Detection
// //     final linesMat = cv.HoughLinesP(
// //       edges,
// //       1,                    // rho
// //       3.14 / 180,           // theta in radians
// //       100,                  // threshold
// //       minLineLength: 50,
// //       maxLineGap: 10,
// //     );
// //     print('linesMat size: ${linesMat.size}, rows: ${linesMat.rows}');
// //
// // // Step 5: Convert linesMat to a list of lines and draw them
// //     final width = img.cols;
// //     final height = img.rows;
// //
// //     for (int i = 0; i < linesMat.rows; i++) {
// //       final row = linesMat.row(i);
// //       final buffer = row.data.buffer.asInt32List();
// //
// //       if (buffer.length >= 4) {
// //         final x1 = buffer[0];
// //         final y1 = buffer[1];
// //         final x2 = buffer[2];
// //         final y2 = buffer[3];
// //
// //         // Avoid division by zero
// //         if (x2 - x1 == 0) {
// //           // Vertical line — draw from top to bottom at x = x1
// //           final pt1 = cv.Point(x1, 0);
// //           final pt2 = cv.Point(x1, height);
// //           cv.line(img, pt1, pt2, cv.Scalar(0, 0, 255), thickness: 1); // Red line
// //         } else {
// //           // Compute slope and intercept
// //           final m = (y2 - y1) / (x2 - x1);
// //           final b = y1 - m * x1;
// //
// //           // Compute points at left (x=0) and right (x=width)
// //           final yAtX0 = b;
// //           final yAtXmax = m * width + b;
// //
// //           final pt1 = cv.Point(0, yAtX0.round());
// //           final pt2 = cv.Point(width, yAtXmax.round());
// //
// //           cv.line(img, pt1, pt2, cv.Scalar(0, 0, 255), thickness: 1); // Red line
// //         }
// //       }
// //     }
// //
// //
// //
// //     // Step 6: Save final result
// //     final lineFile = await _saveMatToFile(img, "step_lines");
// //     _steps.add(lineFile);
// //
// //     // // Step 6: Convert linesMat to list and draw
// //     // final lines = List.generate(linesMat.rows, (i) {
// //     //   final row = linesMat.row(i);
// //     //   final data = row.data.toList(growable: false).cast<int>();
// //     //   print('data : $data');
// //     //   return data; // [x1, y1, x2, y2]
// //     // });
// //     // print('lines : ${lines.length} : ${lines.first}');
// //     //
// //     // for (final line in lines) {
// //     //   if (line.length >=4) {
// //     //     print("line length: ${line.length}");
// //     //     final p1 = cv.Point(line[0], line[1]);
// //     //     final p2 = cv.Point(line[4], line[5]);
// //     //     cv.line(img, p1, p2, cv.Scalar(0, 255, 0), thickness: 2);
// //     //   }
// //     // }
// //     //
// //     // // Step 7: Save final image with lines
// //     // final lineFile = await _saveMatToFile(img, "step_lines");
// //     // _steps.add(lineFile);
// //
// //     setState(() {});
// //
// //
// //     // _startAutoCycle();
// //   }
//
//
//
//   void _startAutoCycle() {
//     _timer?.cancel();
//     _timer = Timer.periodic(Duration(seconds: 3), (_) {
//       setState(() {
//         _currentIndex = (_currentIndex + 1) % _steps.length;
//       });
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Step-by-Step Image Processing"),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.photo_library),
//             onPressed: _pickImage,
//           )
//         ],
//       ),
//       body: Center(
//         child: _steps.isEmpty
//             ? Text("Pick an image to start", style: TextStyle(fontSize: 20))
//             : AnimatedSwitcher(
//                 duration: Duration(milliseconds: 700),
//                 child: Image.file(
//                   _steps[_currentIndex],
//                   key: ValueKey(_steps[_currentIndex].path),
//                   fit: BoxFit.contain,
//                 ),
//               ),
//       ),
//       floatingActionButton: _steps.isEmpty
//           ? null
//           : FloatingActionButton(
//               child: Icon(Icons.skip_next),
//               onPressed: () {
//                 setState(() {
//                   _currentIndex = (_currentIndex + 1) % _steps.length;
//                 });
//               },
//             ),
//     );
//   }
// }
