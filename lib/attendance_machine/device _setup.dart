// import 'package:com.grozziie.printer/attendance_machine/commandlist.dart';
// import 'package:com.grozziie.printer/attendance_machine/device_info.dart';
// import 'package:com.grozziie.printer/features/bottom_nav_bar/view/bottom_nav_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
// import '../common_function/style/app_bar/app_bar.dart';
// import '../common_function/style/slider/slider.dart';
// import '../data_layer/server/repository/product/product_repository.dart';
// import '../utility/shimmer_loading/shimmer_loading.dart';
//
// class DeviceSetup extends StatefulWidget {
//   const DeviceSetup({super.key});
//
//   @override
//   State<DeviceSetup> createState() => _DeviceSetupState();
// }
//
// class _DeviceSetupState extends State<DeviceSetup> {
//   List<String> images = [
//     'attsetting.png',
//     'attex.png',
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     List<String> texts = [
//       AppLocalizations.of(context)!.deviceSettings,
//       AppLocalizations.of(context)!.deviceInfo,
//     ];
//
//     final List<Widget> pages = [
//       Commands(),
//       DeviceInfo(),
//     ];
//
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(
//             builder: (context) => const BottomNavBarScreen(), // Target screen widget
//           ),
//           (route) => false,
//         );
//         return false;
//       },
//       child: Scaffold(
//         appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.deviceSetup),
//         backgroundColor: Colors.white,
//         body: Column(
//           children: [
//             Consumer<ProductRepository>(
//               builder: (context, value, child) {
//                 return SizedBox(
//                   height: 0.2.sh,
//                   child: value.isLoading
//                       ? ShimmerLoading(
//                           height: 0.2.sh,
//                         )
//                       : CommonSlider(
//                           imageUrls: value.attendanceSliderImage,
//                           imageUrlsLink: value.attendanceSliderProductLink,
//                           mark: value.attendanceLinkMark),
//                 );
//               },
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
//                 child: GridView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 3,
//                     crossAxisSpacing: 10,
//                     mainAxisSpacing: 10,
//                   ),
//                   itemCount: pages.length,
//                   itemBuilder: (context, index) {
//                     return InkWell(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => pages[index],
//                           ),
//                         );
//                       },
//                       child: Container(
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(5),
//                           color: Colors.white,
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.grey.withOpacity(0.6),
//                               blurRadius: 4,
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Stack(
//                               alignment: Alignment.center,
//                               children: [
//                                 Image.asset(
//                                   'assets/icons/${images[index]}',
//                                   height: 40,
//                                   width: 40,
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 10.h),
//                             Center(
//                               child: Text(
//                                 texts[index],
//                                 style: TextStyle(
//                                   fontSize: 12.sp,
//                                   color: Theme.of(context).primaryColor,
//                                 ),
//                                 textAlign: TextAlign.center,
//                                 overflow: TextOverflow.ellipsis,
//                                 maxLines: 2,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
