// import 'package:com.grozziie.printer/utility/app_style.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class FunctionButtonWidget extends StatelessWidget {
//   final String imageAssetPath;
//   final String buttonText;
//   final VoidCallback onPressed;
//
//   const FunctionButtonWidget({
//     super.key,
//     required this.imageAssetPath,
//     required this.buttonText,
//     required this.onPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color(0xffFFFFFF),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 2,
//               blurRadius: 7,
//               offset: const Offset(0, 3),
//             ),
//           ],
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Padding(
//           padding: REdgeInsets.symmetric(horizontal: 10, vertical: 5),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Image(
//                   height: 38.h,
//                   image: AssetImage(imageAssetPath),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   buttonText,
//                   overflow: TextOverflow.ellipsis,
//                   textAlign: TextAlign.center,
//                   maxLines: 2,
//                   style: TextStyle(
//                     color: const Color(0xff000000).withOpacity(0.7),
//                     fontSize: 15,
//                     fontFamily: pRegular,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class FunctionButtonWidget2 extends StatelessWidget {
//   final String imageAssetPath;
//   final String buttonText;
//   final VoidCallback onPressed;
//
//   const FunctionButtonWidget2({
//     super.key,
//     required this.imageAssetPath,
//     required this.buttonText,
//     required this.onPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 139.h,
//       width: 133.w,
//       decoration: BoxDecoration(
//         borderRadius:
//             BorderRadius.circular(10), // Adjust border radius as needed
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.5),
//             spreadRadius: 3,
//             blurRadius: 2,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//             primary: Colors.white, // Background color
//             onPrimary: Colors.black, // Text color
//             elevation: 0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.network(
//               imageAssetPath,
//               height: 130, // Adjust as needed
//               width: 130, // Adjust as needed
//               fit: BoxFit.contain,
//             ),
//             const SizedBox(
//               height: 5,
//             ), //#123456
//             Text(buttonText,
//                 overflow: TextOverflow.visible,
//                 textAlign: TextAlign.center,
//                 maxLines: 2,
//                 style: const TextStyle(color: Colors.black87)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class FunctionButtonWidget3 extends StatelessWidget {
//   final String imageAssetPath;
//   final String buttonText;
//   final VoidCallback onPressed;
//
//   const FunctionButtonWidget3({
//     super.key,
//     required this.imageAssetPath,
//     required this.buttonText,
//     required this.onPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 139.h,
//       width: 133.w,
//       decoration: BoxDecoration(
//         borderRadius:
//             BorderRadius.circular(10), // Adjust border radius as needed
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.5),
//             spreadRadius: 3,
//             blurRadius: 2,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//             //padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
//             primary: Colors.white, // Background color
//             onPrimary: Colors.black, // Text color
//             elevation: 0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset(
//               imageAssetPath,
//               height: 100, // Adjust as needed
//               width: 80, // Adjust as needed
//               fit: BoxFit.contain,
//             ),
//             const SizedBox(
//               height: 5,
//             ), //#123456
//             Text(buttonText,
//                 overflow: TextOverflow.visible,
//                 textAlign: TextAlign.center,
//                 maxLines: 2,
//                 style: const TextStyle(color: Colors.black87)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class CustomCard extends StatelessWidget {
//   final String imagePath;
//   final String title;
//   final VoidCallback onTap;
//
//   const CustomCard({
//     required this.imagePath,
//     required this.title,
//     required this.onTap,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         width: 98.w,
//         height: 84.h,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.1),
//               spreadRadius: 2,
//               blurRadius: 7,
//               offset: const Offset(0, 3),
//             ),
//           ],
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Padding(
//           padding: REdgeInsets.all(8),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 flex: 2,
//                 child: Image.asset(imagePath),
//               ),
//               SizedBox(height: 8.h),
//               Expanded(
//                 child: Text(
//                   title,
//                   overflow: TextOverflow.ellipsis,
//                   textAlign: TextAlign.center,
//                   maxLines: 2,
//                   style: TextStyle(
//                     color: const Color(0xff000000).withOpacity(0.7),
//                     fontSize: 12.sp,
//                     fontFamily: pRegular,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
