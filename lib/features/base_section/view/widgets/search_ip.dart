// import 'dart:async';
// import 'dart:convert';
// import 'package:com.grozziie.printer/features/base_section/view/widgets/widget.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:lottie/lottie.dart';
// import 'package:provider/provider.dart';
// import '../../../../attendance_machine/utils/blu_constant.dart';
// import '../../../../common_function/style/button/cancel_button.dart';
// import '../../../../common_function/style/button/card_option_button.dart';
// import '../../../../common_function/style/button/primary_button.dart';
// import '../../../../common_function/style/dialog/dialog.dart';
// import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
// import '../../../../route/route_name.dart';
// import '../../../../utility/constants/colors.dart';
// import '../../../../utility/default_sizes/sizes.dart';
// import '../../../../utility/global_context.dart';
// import '../../../../utility/local_storage/local_data.dart';
// import '../../provider/base_provider.dart';
//
// class SearchIp extends StatefulWidget {
//   const SearchIp({super.key});
//
//   @override
//   State<SearchIp> createState() => _SearchIpState();
// }
//
// class _SearchIpState extends State<SearchIp> {
//   StreamSubscription<List<ScanResult>>? scanSubscription;
//   bool showActionButtons = false;
//   bool finding = true;
//   String? ip;
//   String? password;
//   String? wifiName;
//   TextEditingController nameController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//
//   @override
//   void initState() {
//     super.initState();
//     startDeviceSearch();
//   }
//
//   @override
//   void dispose() {
//     scanSubscription?.cancel();
//     nameController.dispose();
//     super.dispose();
//   }
//
//   Future<void> startDeviceSearch() async {
//     try {
//       final savedDeviceId = await LocalData.getLocalData('dotMacAddress');
//       if (savedDeviceId == null) throw Exception('No saved device ID found');
//       await _startScanningForDevice(savedDeviceId);
//     } catch (e) {
//       print('come mac cache');
//       finding = false;
//       showActionButtons = true;
//       setState(() {});
//     }
//   }
//
//   Future<void> _startScanningForDevice(String savedDeviceId) async {
//     await FlutterBluePlus.stopScan();
//     await scanSubscription?.cancel();
//     await BluetoothConstants.connectedDevice?.disconnect();
//     await Future.delayed(const Duration(milliseconds: 40));
//     finding = true;
//     showActionButtons = false;
//     setState(() {});
//
//     final completer = Completer<void>();
//
//     scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
//       for (ScanResult result in results) {
//         if (result.device.remoteId.toString() == savedDeviceId) {
//           print('Get Device');
//           if (!completer.isCompleted) {
//             await FlutterBluePlus.stopScan();
//             await scanSubscription?.cancel();
//             completer.complete();
//             if (mounted) await connectToDevice(result.device);
//           }
//           return;
//         }
//       }
//     });
//
//     await FlutterBluePlus.startScan();
//     await Future.any([
//       completer.future,
//       Future.delayed(const Duration(seconds: 10)),
//     ]);
//
//     if (!completer.isCompleted) {
//       await FlutterBluePlus.stopScan();
//       await scanSubscription?.cancel();
//       finding = false;
//       showActionButtons = true;
//       setState(() {});
//     }
//   }
//
//   Future<void> connectToDevice(BluetoothDevice device) async {
//     try {
//       await device.connect(autoConnect: false);
//       finding = false;
//       BluetoothConstants.connectedDevice = device;
//       BluetoothConstants.characteristicForRead =
//       await getReadCharacteristicForDot(BluetoothConstants.connectedDevice!);
//       if (mounted) await readAndCalculateBattery();
//       setState(() {});
//     } catch (e) {
//       startDeviceSearch();
//       setState(() {});
//     }
//   }
//
//   Future<void> readAndCalculateBattery() async {
//     try {
//       BluetoothConstants.characteristicForRead =
//       await getReadCharacteristicForDot(BluetoothConstants.connectedDevice!);
//       await Future.delayed(Duration(seconds: 1));
//       final dateValue = await BluetoothConstants.characteristicForRead!.read();
//
//       ip = String.fromCharCodes(dateValue).replaceFirst('IP:', '').trim();
//       await LocalData.saveLocalData('ipForDot', ip);
//       BluetoothConstants.characteristicForRead =
//       await getReadCharacteristicForSDotSSID(BluetoothConstants.connectedDevice!);
//       await Future.delayed(Duration(seconds: 1));
//       final wifi = await BluetoothConstants.characteristicForRead!.read();
//
//       wifiName = utf8
//           .decode(wifi)
//           .replaceFirst('SSID:', '')
//           .replaceAll(RegExp(r'[\r\n\u0000-\u001F\u007F]+'), '')
//           .trim();
//       await LocalData.saveLocalData('wifiForDot', wifiName);
//       await FlutterBluePlus.stopScan();
//
//       if (ip!.contains('0.0.0.0') || ip == null) {
//         finding = false;
//         showActionButtons = true;
//         setState(() {});
//         await FlutterBluePlus.stopScan();
//       } else {
//         final baseProvider = Provider.of<BaseProvider>(context, listen: false);
//
//         await BluetoothConstants.connectedDevice?.disconnect();
//
//         Future.delayed(Duration(milliseconds: 300), () {
//           PrimaryBottomSheet.showBottomSheet(
//             context: context,
//             isDismissible: false,
//             widget: Column(
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
//                     Text(ip.toString(), overflow: TextOverflow.ellipsis),
//                     Text(AppLocalizations.of(context)!.wiFi, overflow: TextOverflow.ellipsis),
//                   ],
//                 ),
//                 SizedBox(height: DSizes.spaceBtwItems.h),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pushNamed(context, RouteNames.mainScreen);
//                       },
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.arrow_back_ios,
//                             color: Colors.black,
//                             size: 20,
//                           ),
//                           Text(
//                             AppLocalizations.of(context)!.dotPrinter,
//                             style: TextStyle(fontSize: 14),
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 1,
//                           ),
//                         ],
//                       ),
//                     ),
//                     buildAddAnotherDeviceButton(
//                       context: context,
//                       printerTitle: AppLocalizations.of(context)!.dotPrinter,
//                       deviceKey: 'dotDevice',
//                       type: 'DOT',
//                       dashboardRoute: RouteNames.dotLabelDashboardScreen,
//                       baseProvider: baseProvider,
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: DSizes.spaceBtwItems.h),
//                 Row(
//                   children: [
//                     CardOptionButton(
//                       imagePath: 'assets/home/document.png',
//                       title: AppLocalizations.of(context)!.documentPrint,
//                       onTap: () {
//                         //Navigator.pop(context);
//                         Navigator.pushNamed(context, RouteNames.mainScreen);
//                         PrimaryBottomSheet.pickerBottomSheet(
//                           context: context,
//                           onPressed: (bool allowMultiple) async {
//                             if (allowMultiple) {
//                               baseProvider.selectMultipleDocument(context, 'DOT');
//                             } else {
//                               await baseProvider.pickFile(context, allowMultiple, 'DOT');
//                             }
//                           },
//                         );
//                       },
//                     ),
//                     SizedBox(width: DSizes.spaceBtwItems.w),
//                     CardOptionButton(
//                       height: 100.h,
//                       imagePath: 'assets/home/label.png',
//                       title: AppLocalizations.of(context)!.labelPrint,
//                       onTap: () {
//                         Navigator.pop(context);
//                         Navigator.pushNamed(context, RouteNames.dotLabelDashboardScreen);
//                       },
//                     ),
//                   ],
//                 )
//               ],
//             ),
//           );
//         });
//       }
//     } catch (e) {
//       finding = false;
//       showActionButtons = true;
//       setState(() {});
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) async {
//         if (!didPop) {
//           await FlutterBluePlus.stopScan();
//           await BluetoothConstants.connectedDevice?.disconnect();
//           await scanSubscription?.cancel();
//           Navigator.pushNamed(context, RouteNames.mainScreen);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 0,
//           centerTitle: true,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
//             onPressed: () async {
//               await FlutterBluePlus.stopScan();
//               await BluetoothConstants.connectedDevice?.disconnect();
//               await scanSubscription?.cancel();
//               await Navigator.pushNamed(context, RouteNames.mainScreen);
//             },
//           ),
//           title: Text(AppLocalizations.of(context)!.findDevice,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(fontSize: 20.sp, color: Colors.black87)),
//           actions: [
//             ElevatedButton(
//               style: ButtonStyle(
//                 backgroundColor: WidgetStateProperty.all<Color>(DColors.white),
//                 side: WidgetStateProperty.all<BorderSide>(BorderSide(color: DColors.primary, width: 2.0)),
//               ),
//               onPressed: finding
//                   ? null
//                   : () async {
//                 await FlutterBluePlus.stopScan();
//                 _showIPChangeDialog(context);
//               },
//               child: Text(AppLocalizations.of(context)!.inputIp,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: Theme.of(context).textTheme.labelMedium!.copyWith(color: DColors.primary)),
//             ),
//             IconButton(
//               icon: Icon(Icons.print),
//               onPressed: finding
//                   ? null
//                   : () async {
//                 final baseProvider = Provider.of<BaseProvider>(context, listen: false);
//                 PrimaryBottomSheet.showBottomSheet(
//                   context: context,
//                   bottomTitle: Text(AppLocalizations.of(context)!.dotPrinter),
//                   widget: buildScanManualOptions(
//                     context: context,
//                     deviceKey: 'dotDevice',
//                     printerTitle: AppLocalizations.of(context)!.dotPrinter,
//                     type: 'DOT',
//                     dashboardRoute: RouteNames.dotLabelDashboardScreen,
//                     baseProvider: baseProvider,
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 24.w),
//           child: Center(
//             child: Column(
//               //mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 120.h),
//                 if (finding)
//                   Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Lottie.asset('assets/animation/find.json', height: 250.h),
//                         SizedBox(height: 20.h),
//                         Text(
//                           AppLocalizations.of(context)!.searching,
//                           textAlign: TextAlign.center,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: TextStyle(fontSize: 14.sp, color: Colors.black.withOpacity(0.7)),
//                         ),
//                         SizedBox(height: DSizes.spaceBtwInputFields),
//                         Text(
//                           AppLocalizations.of(context)!.searchMessage,
//                           textAlign: TextAlign.center,
//                           style: TextStyle(fontSize: 12.sp, color: Colors.black.withOpacity(0.7)),
//                         ),
//                       ],
//                     ),
//                   ),
//
//                 ///
//                 if (!finding && !showActionButtons) ...[
//                   if (wifiName != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 12.0),
//                       child: Text(
//                         '${AppLocalizations.of(context)!.wifiName}: $wifiName',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(fontSize: 16.sp, color: Colors.black87),
//                       ),
//                     ),
//                   if (ip != null)
//                     Text(
//                       '${AppLocalizations.of(context)!.iP}: $ip',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(fontSize: 16.sp, color: Colors.black87),
//                     ),
//                   if (password != null)
//                     Text(
//                       '${AppLocalizations.of(context)!.password}: $password',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(fontSize: 16.sp, color: Colors.black87),
//                     ),
//                 ],
//                 SizedBox(height: 30.h),
//
//                 if (showActionButtons && !finding)
//                   Column(
//                     children: [
//                       Text(AppLocalizations.of(context)!.noDevicesFound,
//                           textAlign: TextAlign.start,
//                           style: TextStyle(fontSize: 14.sp, color: Colors.black.withOpacity(0.7))),
//                       SizedBox(height: 60.h),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: CancelButton(
//                               onPressed: () async {
//                                 ip = await LocalData.getLocalData('ipForDot');
//                                 wifiName = await LocalData.getLocalData('wifiForDot');
//
//                                 if (ip == null || ip!.contains('0.0.0.0')) {
//                                   PrimaryDialog.basicDialog(
//                                       context: context,
//                                       barrierDismissible: false,
//                                       tittle: AppLocalizations.of(context)!.notice,
//                                       message: AppLocalizations.of(context)!.setIpForYourMachine,
//                                       buttonTittle: AppLocalizations.of(context)!.oK,
//                                       onPressedDiscard: () async {
//                                         Navigator.of(context).pop();
//                                       });
//
//                                   return;
//                                 }
//                                 finding = false;
//                                 showActionButtons = false;
//
//                                 setState(() {});
//
//                                 ///Navigator.pushNamed(context, RouteNames.mainScreen);
//                                 Future.delayed(Duration(milliseconds: 300), () async {
//                                   final globalContext = GlobalContext.navigatorKey.currentContext!;
//                                   final baseProvider =
//                                   Provider.of<BaseProvider>(globalContext, listen: false);
//
//                                   final titleText =
//                                       AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
//                                           .dotPrinter;
//                                   final titleStyle = TextStyle(fontSize: 14);
//
//                                   await BluetoothConstants.connectedDevice?.disconnect();
//
//                                   Future.delayed(Duration(milliseconds: 300), () {
//                                     PrimaryBottomSheet.showBottomSheet(
//                                       context: GlobalContext.navigatorKey.currentContext!,
//                                       isDismissible: false,
//                                       widget: Column(
//                                         children: [
//                                           Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
//                                               SizedBox(width: 8),
//                                               Text(ip.toString(), overflow: TextOverflow.ellipsis),
//                                               SizedBox(width: 8),
//                                               Text(
//                                                   AppLocalizations.of(
//                                                       GlobalContext.navigatorKey.currentContext!)!
//                                                       .wiFi,
//                                                   overflow: TextOverflow.ellipsis),
//                                             ],
//                                           ),
//                                           SizedBox(height: DSizes.spaceBtwItems.h),
//                                           Row(
//                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                             children: [
//                                               GestureDetector(
//                                                 onTap: () {
//                                                   Navigator.pushNamed(
//                                                       GlobalContext.navigatorKey.currentContext!,
//                                                       RouteNames.mainScreen);
//                                                 },
//                                                 child: Row(
//                                                   children: [
//                                                     Icon(
//                                                       Icons.arrow_back_ios,
//                                                       color: Colors.black,
//                                                       size: 20,
//                                                     ),
//                                                     Text(titleText, style: titleStyle),
//                                                   ],
//                                                 ),
//                                               ),
//                                               buildAddAnotherDeviceButton(
//                                                 context: GlobalContext.navigatorKey.currentContext!,
//                                                 printerTitle: titleText,
//                                                 deviceKey: 'dotDevice',
//                                                 type: 'DOT',
//                                                 dashboardRoute: RouteNames.dotLabelDashboardScreen,
//                                                 baseProvider: baseProvider,
//                                               ),
//                                             ],
//                                           ),
//                                           SizedBox(
//                                             height: DSizes.spaceBtwItems.h,
//                                           ),
//                                           Row(
//                                             children: [
//                                               CardOptionButton(
//                                                 imagePath: 'assets/home/document.png',
//                                                 title: AppLocalizations.of(
//                                                     GlobalContext.navigatorKey.currentContext!)!
//                                                     .documentPrint,
//                                                 onTap: () {
//                                                   // Navigator.pop(context);
//                                                   Navigator.pushNamed(
//                                                       GlobalContext.navigatorKey.currentContext!,
//                                                       RouteNames.mainScreen);
//                                                   PrimaryBottomSheet.pickerBottomSheet(
//                                                     context: GlobalContext.navigatorKey.currentContext!,
//                                                     onPressed: (bool allowMultiple) async {
//                                                       if (allowMultiple) {
//                                                         baseProvider.selectMultipleDocument(
//                                                             GlobalContext.navigatorKey.currentContext!,
//                                                             'DOT');
//                                                       } else {
//                                                         await baseProvider.pickFile(
//                                                             GlobalContext.navigatorKey.currentContext!,
//                                                             allowMultiple,
//                                                             'DOT');
//                                                       }
//                                                     },
//                                                   );
//                                                 },
//                                               ),
//                                               SizedBox(width: DSizes.spaceBtwItems.w),
//                                               CardOptionButton(
//                                                 height: 100.h,
//                                                 imagePath: 'assets/home/label.png',
//                                                 title: AppLocalizations.of(
//                                                     GlobalContext.navigatorKey.currentContext!)!
//                                                     .labelPrint,
//                                                 onTap: () {
//                                                   //Navigator.pop(context);
//                                                   Navigator.pushNamed(
//                                                       GlobalContext.navigatorKey.currentContext!,
//                                                       RouteNames.dotLabelDashboardScreen);
//                                                 },
//                                               ),
//                                             ],
//                                           )
//                                         ],
//                                       ),
//                                     );
//                                   });
//                                 });
//                               },
//                               height: DSizes.buttonHeight,
//                               tittle: AppLocalizations.of(context)!.skip,
//                             ),
//                           ),
//                           SizedBox(width: DSizes.spaceBtwItems),
//                           Expanded(
//                             child: PrimaryButton(
//                               onPressed: () async {
//                                 FlutterBluePlus.stopScan();
//
//                                 BluetoothConstants.connectedDevice?.disconnect();
//                                 scanSubscription?.cancel();
//
//                                 setState(() {
//                                   showActionButtons = false;
//                                   finding = true;
//                                 });
//
//                                 startDeviceSearch();
//                               },
//                               height: DSizes.buttonHeight,
//                               tittleText: Text(AppLocalizations.of(context)!.refresh),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 40.h),
//                       RichText(
//                         text: TextSpan(
//                           style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.sp),
//                           children: [
//                             TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
//                             TextSpan(
//                                 text:
//                                 '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.skipText}\n'),
//                             TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
//                             TextSpan(
//                                 text:
//                                 '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.refreshText}\n'),
//                             TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
//                             TextSpan(
//                                 text:
//                                 '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.inputIpText}\n'),
//                             TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
//                             TextSpan(
//                                 text:
//                                 '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.printerIconText}\n'),
//                             TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
//                             TextSpan(text: '${AppLocalizations.of(context)!.searchMessage}\n'),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: 10.h),
//                     ],
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showIPChangeDialog(BuildContext context) async {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(AppLocalizations.of(context)!.enterIp, style: Theme.of(context).textTheme.titleSmall),
//           content: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextFormField(
//                   controller: nameController,
//                   keyboardType: TextInputType.number,
//                   decoration: InputDecoration(
//                     floatingLabelBehavior: FloatingLabelBehavior.never,
//                     hintText: AppLocalizations.of(context)!.enterIp,
//                   ),
//                   validator: (value) {
//                     final ipRegex = RegExp(
//                         r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$');
//                     if (value == null || value.isEmpty) return AppLocalizations.of(context)!.iPIsRequired;
//                     if (!ipRegex.hasMatch(value)) return AppLocalizations.of(context)!.invalidIpFormat;
//                     return null;
//                   },
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 Flexible(child: CancelButton(height: 44, tittle: AppLocalizations.of(context)!.cancel)),
//                 const SizedBox(width: 16),
//                 Flexible(
//                   child: PrimaryButton(
//                       height: 44,
//                       onPressed: () async {
//                         if (!_formKey.currentState!.validate()) return;
//
//                         finding = false;
//                         showActionButtons = false;
//                         ip = nameController.text;
//
//                         if (mounted) setState(() {});
//                         await LocalData.saveLocalData('ipForDot', nameController.text);
//
//                         final titleText = AppLocalizations.of(context)!.dotPrinter;
//                         final titleStyle = TextStyle(fontSize: 14);
//
//                         final baseProvider = Provider.of<BaseProvider>(context, listen: false);
//
//                         Navigator.of(context).pop();
//
//                         await BluetoothConstants.connectedDevice?.disconnect();
//
//                         Future.delayed(Duration(milliseconds: 300), () {
//                           PrimaryBottomSheet.showBottomSheet(
//                             context: GlobalContext.navigatorKey.currentContext!,
//                             isDismissible: false,
//                             widget: Column(
//                               children: [
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     if (wifiName != null)
//                                       Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
//                                     SizedBox(width: 8),
//                                     Text(nameController.text, overflow: TextOverflow.ellipsis),
//                                     SizedBox(width: 8),
//                                     Text(
//                                         AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.wiFi,
//                                         overflow: TextOverflow.ellipsis),
//                                   ],
//                                 ),
//                                 SizedBox(height: DSizes.spaceBtwItems.h),
//                                 Row(
//                                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     GestureDetector(
//                                       onTap: () {
//                                         Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
//                                             RouteNames.mainScreen);
//                                       },
//                                       child: Row(
//                                         children: [
//                                           Icon(
//                                             Icons.arrow_back_ios,
//                                             color: Colors.black,
//                                             size: 20,
//                                           ),
//                                           Text(titleText, style: titleStyle),
//                                         ],
//                                       ),
//                                     ),
//                                     buildAddAnotherDeviceButton(
//                                       context: GlobalContext.navigatorKey.currentContext!,
//                                       printerTitle: titleText,
//                                       deviceKey: 'dotDevice',
//                                       type: 'DOT',
//                                       dashboardRoute: RouteNames.dotLabelDashboardScreen,
//                                       baseProvider: baseProvider,
//                                     ),
//                                   ],
//                                 ),
//                                 SizedBox(height: DSizes.spaceBtwItems.h),
//                                 Row(
//                                   children: [
//                                     CardOptionButton(
//                                       imagePath: 'assets/home/document.png',
//                                       title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
//                                           .documentPrint,
//                                       onTap: () {
//                                         // Navigator.pop(context);
//                                         Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
//                                             RouteNames.mainScreen);
//                                         PrimaryBottomSheet.pickerBottomSheet(
//                                           context: GlobalContext.navigatorKey.currentContext!,
//                                           onPressed: (bool allowMultiple) async {
//                                             if (allowMultiple) {
//                                               baseProvider.selectMultipleDocument(
//                                                   GlobalContext.navigatorKey.currentContext!, 'DOT');
//                                             } else {
//                                               await baseProvider.pickFile(
//                                                   GlobalContext.navigatorKey.currentContext!,
//                                                   allowMultiple,
//                                                   'DOT');
//                                             }
//                                           },
//                                         );
//                                       },
//                                     ),
//                                     SizedBox(width: DSizes.spaceBtwItems.w),
//                                     CardOptionButton(
//                                       height: 100.h,
//                                       imagePath: 'assets/home/label.png',
//                                       title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
//                                           .labelPrint,
//                                       onTap: () {
//                                         //Navigator.pop(context);
//                                         Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
//                                             RouteNames.dotLabelDashboardScreen);
//                                       },
//                                     ),
//                                   ],
//                                 )
//                               ],
//                             ),
//                           );
//                         });
//                       },
//                       tittleText: Text(AppLocalizations.of(context)!.set)),
//                 )
//               ],
//             )
//           ],
//         );
//       },
//     );
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:com.grozziie.printer/features/base_section/view/widgets/widget.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../common_function/style/button/cancel_button.dart';
import '../../../../common_function/style/button/card_option_button.dart';
import '../../../../common_function/style/button/primary_button.dart';
import '../../../../common_function/style/dialog/dialog.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/default_sizes/sizes.dart';
import '../../../../utility/global_context.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../auto_chatboot/global_state.dart';
import '../../provider/base_provider.dart';

class SearchIp extends StatefulWidget {
  final String deviceName;
  const SearchIp({super.key, required this.deviceName});

  @override
  State<SearchIp> createState() => _SearchIpState();
}

class _SearchIpState extends State<SearchIp> {
  StreamSubscription<List<ScanResult>>? scanSubscription;
  bool showActionButtons = false;
  bool finding = true;
  String? ip;
  String? password;
  String? wifiName;
  TextEditingController nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int scanRetryCount = 0;
  final int maxScanRetries = 3;

  @override
  void initState() {
    super.initState();
    startDeviceSearch();
  }

  @override
  void dispose() {
    scanSubscription?.cancel();
    nameController.dispose();
    super.dispose();
  }

  Future<void> startDeviceSearch() async {
    String? savedDeviceId;
    if (widget.deviceName == 'thermalDevice') {
      savedDeviceId = await LocalData.getLocalData('thermalMacAddress');
    } else {
      savedDeviceId = await LocalData.getLocalData('dotMacAddress');
    }
    print('come $savedDeviceId');
    print('come with service');

    if (savedDeviceId == null) {
      await BluetoothConstants.connectedDevice?.disconnect();
      finding = false;
      showActionButtons = true;
      if (mounted) setState(() {});
      return;
    }
    _startScanningForDevice(savedDeviceId);
  }
/*
  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();
    await scanSubscription?.cancel();
    await Future.delayed(const Duration(milliseconds: 40));

    finding = true;
    showActionButtons = false;
    setState(() {});

    print('Start scanning for $savedDeviceId');

    final completer = Completer<void>();

    scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult result in results) {
        final deviceId = result.device.remoteId.toString();
        print('Found device: $deviceId');

        if (deviceId == savedDeviceId) {
          print('Matched device: $deviceId');

          if (!completer.isCompleted) {
            try {
              await FlutterBluePlus.stopScan();
              await scanSubscription?.cancel();
              completer.complete();
              print('Connecting to device...');
              await connectToDevice(result.device);
            } catch (e) {
              print('Error during connection: $e');
              await BluetoothConstants.connectedDevice?.disconnect();
              finding = false;
              showActionButtons = true;
              setState(() {});
            }
          }
          return;
        }
      }
    });

    // Start scanning
    await FlutterBluePlus.startScan();

    // Wait for either device connection or timeout
    await Future.any([
      completer.future,
      Future.delayed(const Duration(seconds: 10)),
    ]);

    // If timeout occurred
    if (!completer.isCompleted) {
      print('Device not found within timeout.');
      await FlutterBluePlus.stopScan();
      await scanSubscription?.cancel();
      await BluetoothConstants.connectedDevice?.disconnect();
      finding = false;
      showActionButtons = true;

      setState(() {});
    }
  }*/

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    await FlutterBluePlus.stopScan();
    await scanSubscription?.cancel();
    await Future.delayed(const Duration(milliseconds: 40));

    finding = true;
    showActionButtons = false;
    if (mounted) setState(() {});

    print('Start scanning for $savedDeviceId');
    final completer = Completer<void>();

    /*scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult result in results) {
        final deviceId = result.device.remoteId.toString();
        final rssi = result.rssi;
        final connectable = result.advertisementData.connectable;

        print('Found device: $deviceId (RSSI: $rssi, connectable: $connectable)');

        print('savedDeviceId $savedDeviceId');

        if (deviceId != savedDeviceId) continue;

        // iOS specific: skip non-connectable devices
        if (Platform.isIOS && connectable == false) {
          print('Skipping non-connectable iOS device: $deviceId');
          continue;
        }

        print('Matched and confirmed device: $deviceId');

        if (!completer.isCompleted) {
          try {
            await FlutterBluePlus.stopScan();
            await scanSubscription?.cancel();
            scanSubscription = null;
            completer.complete();

            print('Connecting to device...');
            await connectToDevice(result.device);
          } catch (e) {
            print('Error during connection: $e');
            await BluetoothConstants.connectedDevice?.disconnect();
            finding = false;
            showActionButtons = true;
            if (mounted) setState(() {});
          }
        }
        return;
      }
    });*/

    scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult result in results) {
        final deviceId = result.device.remoteId.toString();
        if (deviceId != savedDeviceId) continue;
        print("Found MATCH device: $deviceId");

        if (!completer.isCompleted) {
          try {
            await scanSubscription?.cancel();
            scanSubscription = null;

            await FlutterBluePlus.stopScan();

            completer.complete();

            print("Connecting to device...");
            await connectToDevice(result.device);
          } catch (e) {
            print("Error during connection: $e");
            return;
          }
        }

        return;
      }
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));

    // Wait for connection or timeout
    await Future.any([
      completer.future,
      Future.delayed(const Duration(seconds: 10)),
    ]);

    if (!completer.isCompleted) {
      print('Device not found within timeout.');
      await FlutterBluePlus.stopScan();
      await scanSubscription?.cancel();
      await BluetoothConstants.connectedDevice?.disconnect();
      finding = false;
      showActionButtons = true;
      if (mounted) setState(() {});
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      await BluetoothConstants.connectedDevice?.disconnect();
      await device.connect(timeout: Duration(seconds: 1));
      print('come 7');
      //finding = false;//wait for read data
      BluetoothConstants.connectedDevice = device;
      BluetoothConstants.characteristicForRead =
      await getReadCharacteristicForDot(BluetoothConstants.connectedDevice!);
      print('come 8');
      if (mounted) await readAndCalculateBattery();
      print('come 15');
      setState(() {});
    } catch (e) {
      print('come 16');
      startDeviceSearch();
      setState(() {});
    }
  }

  Future<void> readAndCalculateBattery() async {
    try {
      BluetoothConstants.characteristicForRead =
      await getReadCharacteristicForDot(BluetoothConstants.connectedDevice!);
      await Future.delayed(Duration(seconds: 1));
      final dateValue = await BluetoothConstants.characteristicForRead!.read();
      ip = String.fromCharCodes(dateValue).replaceFirst('IP:', '').trim();
      if (widget.deviceName == 'thermalDevice') {
        await LocalData.saveLocalData('ipForThermal', ip);
        BluetoothConstants.characteristicForRead =
        await getReadCharacteristicForSDotSSID(BluetoothConstants.connectedDevice!);
        await Future.delayed(Duration(seconds: 1));
        final wifi = await BluetoothConstants.characteristicForRead!.read();

        wifiName = utf8
            .decode(wifi)
            .replaceFirst('SSID:', '')
            .replaceAll(RegExp(r'[\r\n\u0000-\u001F\u007F]+'), '')
            .trim();
        await LocalData.saveLocalData('wifiForThermal', wifiName);
        await FlutterBluePlus.stopScan();
        print('come 9');

        if (ip == null || ip == "0.0.0.0" || ip!.contains("0.0.0.0")) {
          print('❌ Invalid IP: $ip');

          scanRetryCount++;
          await BluetoothConstants.connectedDevice?.disconnect();
          await FlutterBluePlus.stopScan();

          if (scanRetryCount < maxScanRetries) {
            print(' Attempt $scanRetryCount');
            await Future.delayed(Duration(milliseconds: 300));
            await startDeviceSearch();
            return;
          } else {
            print(' Max reached.');
            finding = false;
            showActionButtons = true;
            await FlutterBluePlus.stopScan();
            if (mounted) setState(() {});
            return;
          }

          /*finding = false;
        showActionButtons = true;
        await BluetoothConstants.connectedDevice?.disconnect();
        for (var i = 0; i < 2; i++) {
          startDeviceSearch();
        }

        setState(() {});
        await FlutterBluePlus.stopScan();
          print('come 10');*/
        } else {
          finding = false;
          setState(() {});
          final baseProvider = Provider.of<BaseProvider>(context, listen: false);

          await BluetoothConstants.connectedDevice?.disconnect();
          print('come 11');
          Future.delayed(Duration(milliseconds: 300), () {
            PrimaryBottomSheet.showBottomSheet(
              context: context,
              isDismissible: false,
              widget: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                      Text(ip.toString(), overflow: TextOverflow.ellipsis),
                      Text(AppLocalizations.of(context)!.wiFi, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                  SizedBox(height: DSizes.spaceBtwItems.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, RouteNames.mainScreen);
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.arrow_back_ios,
                              color: Colors.black,
                              size: 20,
                            ),
                            Text(
                              AppLocalizations.of(context)!.thermalPrinter,
                              style: TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      buildAddAnotherDeviceButton(
                        context: context,
                        printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                        deviceKey: 'thermalDevice',
                        type: 'THERMAL',
                        dashboardRoute: RouteNames.thermalLabelDashboardScreen,
                        baseProvider: baseProvider,
                      ),
                    ],
                  ),
                  SizedBox(height: DSizes.spaceBtwItems.h),
                  currentModule.value == ModuleType.onlinePrinter
                      ? SizedBox.shrink()
                      : Row(
                    children: [
                      CardOptionButton(
                        imagePath: 'assets/home/document.png',
                        title: AppLocalizations.of(context)!.documentPrint,
                        onTap: () {
                          //Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.mainScreen);
                          PrimaryBottomSheet.pickerBottomSheet(
                            context: context,
                            onPressed: (bool allowMultiple) async {
                              if (allowMultiple) {
                                baseProvider.selectMultipleDocument(context, 'THERMAL');
                              } else {
                                await baseProvider.pickFile(context, allowMultiple, 'THERMAL');
                              }
                            },
                          );
                        },
                      ),
                      SizedBox(width: DSizes.spaceBtwItems.w),
                      CardOptionButton(
                        height: 100.h,
                        imagePath: 'assets/home/label.png',
                        title: AppLocalizations.of(context)!.labelPrint,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.thermalLabelDashboardScreen);
                        },
                      ),
                    ],
                  )
                ],
              ),
            );
          });
        }
      } else {
        await LocalData.saveLocalData('ipForDot', ip);
        BluetoothConstants.characteristicForRead =
        await getReadCharacteristicForSDotSSID(BluetoothConstants.connectedDevice!);
        await Future.delayed(Duration(seconds: 1));
        final wifi = await BluetoothConstants.characteristicForRead!.read();

        wifiName = utf8
            .decode(wifi)
            .replaceFirst('SSID:', '')
            .replaceAll(RegExp(r'[\r\n\u0000-\u001F\u007F]+'), '')
            .trim();
        await LocalData.saveLocalData('wifiForDot', wifiName);
        await FlutterBluePlus.stopScan();
        print('come 9');

        if (ip == null || ip == "0.0.0.0" || ip!.contains("0.0.0.0")) {
          print('❌ Invalid IP: $ip');

          scanRetryCount++;
          await BluetoothConstants.connectedDevice?.disconnect();
          await FlutterBluePlus.stopScan();

          if (scanRetryCount < maxScanRetries) {
            print(' Attempt $scanRetryCount');
            await Future.delayed(Duration(milliseconds: 300));
            await startDeviceSearch();
            return;
          } else {
            print(' Max reached.');
            finding = false;
            showActionButtons = true;
            await FlutterBluePlus.stopScan();
            if (mounted) setState(() {});
            return;
          }
        } else {
          finding = false;
          setState(() {});
          final baseProvider = Provider.of<BaseProvider>(context, listen: false);

          await BluetoothConstants.connectedDevice?.disconnect();
          print('come 11');
          Future.delayed(Duration(milliseconds: 300), () {
            PrimaryBottomSheet.showBottomSheet(
              context: context,
              isDismissible: false,
              widget: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                      Text(ip.toString(), overflow: TextOverflow.ellipsis),
                      Text(AppLocalizations.of(context)!.wiFi, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                  SizedBox(height: DSizes.spaceBtwItems.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, RouteNames.mainScreen);
                        },
                        child: Row(
                          children: [
                            Icon(
                              Icons.arrow_back_ios,
                              color: Colors.black,
                              size: 20,
                            ),
                            Text(
                              AppLocalizations.of(context)!.dotPrinter,
                              style: TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      buildAddAnotherDeviceButton(
                        context: context,
                        printerTitle: AppLocalizations.of(context)!.dotPrinter,
                        deviceKey: 'dotDevice',
                        type: 'DOT',
                        dashboardRoute: RouteNames.dotLabelDashboardScreen,
                        baseProvider: baseProvider,
                      ),
                    ],
                  ),
                  SizedBox(height: DSizes.spaceBtwItems.h),
                  Row(
                    children: [
                      CardOptionButton(
                        imagePath: 'assets/home/document.png',
                        title: AppLocalizations.of(context)!.documentPrint,
                        onTap: () {
                          //Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.mainScreen);
                          PrimaryBottomSheet.pickerBottomSheet(
                            context: context,
                            onPressed: (bool allowMultiple) async {
                              if (allowMultiple) {
                                baseProvider.selectMultipleDocument(context, 'DOT');
                              } else {
                                await baseProvider.pickFile(context, allowMultiple, 'DOT');
                              }
                            },
                          );
                        },
                      ),
                      SizedBox(width: DSizes.spaceBtwItems.w),
                      CardOptionButton(
                        height: 100.h,
                        imagePath: 'assets/home/label.png',
                        title: AppLocalizations.of(context)!.labelPrint,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, RouteNames.dotLabelDashboardScreen);
                        },
                      ),
                    ],
                  )
                ],
              ),
            );
          });
        }
      }
    } catch (e) {
      finding = false;
      showActionButtons = true;
      await BluetoothConstants.connectedDevice?.disconnect();
      print('come 12');
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () async {
            await FlutterBluePlus.stopScan();
            await BluetoothConstants.connectedDevice?.disconnect();
            await scanSubscription?.cancel();
            await Navigator.pushNamed(context, RouteNames.mainScreen);
          },
        ),
        title: Text(AppLocalizations.of(context)!.findDevice,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 20.sp, color: Colors.black87)),
        actions: [
          ElevatedButton(
            onPressed: finding
                ? null
                : () async {
              await FlutterBluePlus.stopScan();
              _showIPChangeDialog(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white, // Button background color
              foregroundColor: DColors.primary, // Text color
              side: BorderSide(color: DColors.primary, width: 2), // Border color and width
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8), // Rounded corners
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Text(AppLocalizations.of(context)!.inputIp,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(color: DColors.primary)),
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: finding
                ? null
                : () async {
              final baseProvider = Provider.of<BaseProvider>(context, listen: false);
              (widget.deviceName == 'thermalDevice')
                  ? PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(AppLocalizations.of(context)!.thermalPrinter),
                widget: buildScanManualOptions(
                  context: context,
                  deviceKey: 'thermalDevice',
                  printerTitle: AppLocalizations.of(context)!.thermalPrinter,
                  type: 'THERMAL',
                  dashboardRoute: RouteNames.thermalLabelDashboardScreen,
                  baseProvider: baseProvider,
                ),
              )
                  : PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(AppLocalizations.of(context)!.dotPrinter),
                widget: buildScanManualOptions(
                  context: context,
                  deviceKey: 'dotDevice',
                  printerTitle: AppLocalizations.of(context)!.dotPrinter,
                  type: 'DOT',
                  dashboardRoute: RouteNames.dotLabelDashboardScreen,
                  baseProvider: baseProvider,
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Center(
          child: Column(
            //mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 120.h),
              if (finding)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Lottie.asset('assets/animation/find.json', height: 250.h),
                      SizedBox(height: 20.h),
                      Text(
                        AppLocalizations.of(context)!.searching,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14.sp, color: Colors.black.withOpacity(0.7)),
                      ),
                      SizedBox(height: DSizes.spaceBtwInputFields),
                      Text(
                        AppLocalizations.of(context)!.searchMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp, color: Colors.black.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),

              ///
              if (!finding && !showActionButtons) ...[
                if (wifiName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Text(
                      '${AppLocalizations.of(context)!.wifiName}: $wifiName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp, color: Colors.black87),
                    ),
                  ),
                if (ip != null)
                  Text(
                    '${AppLocalizations.of(context)!.iP}: $ip',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16.sp, color: Colors.black87),
                  ),
                if (password != null)
                  Text(
                    '${AppLocalizations.of(context)!.password}: $password',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16.sp, color: Colors.black87),
                  ),
              ],
              SizedBox(height: 30.h),

              if (showActionButtons && !finding)
                Column(
                  children: [
                    Text(AppLocalizations.of(context)!.noDevicesFound,
                        textAlign: TextAlign.start,
                        style: TextStyle(fontSize: 14.sp, color: Colors.black.withOpacity(0.7))),
                    SizedBox(height: 60.h),
                    Row(
                      children: [
                        Expanded(
                          child: CancelButton(
                            onPressed: () async {
                              if (widget.deviceName == 'thermalDevice') {
                                ip = await LocalData.getLocalData('ipForThermal');
                                wifiName = await LocalData.getLocalData('wifiForThermal');

                                if (ip == null || ip!.contains('0.0.0.0')) {
                                  PrimaryDialog.basicDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      tittle: AppLocalizations.of(context)!.notice,
                                      message: AppLocalizations.of(context)!.setIpForYourMachine,
                                      buttonTittle: AppLocalizations.of(context)!.oK,
                                      onPressedDiscard: () async {
                                        Navigator.of(context).pop();
                                      });

                                  return;
                                }
                                finding = false;
                                showActionButtons = false;

                                setState(() {});

                                ///Navigator.pushNamed(context, RouteNames.mainScreen);
                                Future.delayed(Duration(milliseconds: 300), () async {
                                  final globalContext = GlobalContext.navigatorKey.currentContext!;
                                  final baseProvider =
                                  Provider.of<BaseProvider>(globalContext, listen: false);

                                  final titleText =
                                      AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                          .thermalPrinter;
                                  final titleStyle = TextStyle(fontSize: 14);

                                  await BluetoothConstants.connectedDevice?.disconnect();

                                  Future.delayed(Duration(milliseconds: 300), () {
                                    PrimaryBottomSheet.showBottomSheet(
                                      context: GlobalContext.navigatorKey.currentContext!,
                                      isDismissible: false,
                                      widget: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                                              SizedBox(width: 8),
                                              Text(ip.toString(), overflow: TextOverflow.ellipsis),
                                              SizedBox(width: 8),
                                              Text(
                                                  AppLocalizations.of(
                                                      GlobalContext.navigatorKey.currentContext!)!
                                                      .wiFi,
                                                  overflow: TextOverflow.ellipsis),
                                            ],
                                          ),
                                          SizedBox(height: DSizes.spaceBtwItems.h),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.mainScreen);
                                                },
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.arrow_back_ios,
                                                      color: Colors.black,
                                                      size: 20,
                                                    ),
                                                    Text(titleText, style: titleStyle),
                                                  ],
                                                ),
                                              ),
                                              buildAddAnotherDeviceButton(
                                                context: GlobalContext.navigatorKey.currentContext!,
                                                printerTitle: titleText,
                                                deviceKey: 'thermalDevice',
                                                type: 'THERMAL',
                                                dashboardRoute: RouteNames.thermalLabelDashboardScreen,
                                                baseProvider: baseProvider,
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: DSizes.spaceBtwItems.h,
                                          ),
                                          Row(
                                            children: [
                                              CardOptionButton(
                                                imagePath: 'assets/home/document.png',
                                                title: AppLocalizations.of(
                                                    GlobalContext.navigatorKey.currentContext!)!
                                                    .documentPrint,
                                                onTap: () {
                                                  // Navigator.pop(context);
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.mainScreen);
                                                  PrimaryBottomSheet.pickerBottomSheet(
                                                    context: GlobalContext.navigatorKey.currentContext!,
                                                    onPressed: (bool allowMultiple) async {
                                                      if (allowMultiple) {
                                                        baseProvider.selectMultipleDocument(
                                                            GlobalContext.navigatorKey.currentContext!,
                                                            'THERMAL');
                                                      } else {
                                                        await baseProvider.pickFile(
                                                            GlobalContext.navigatorKey.currentContext!,
                                                            allowMultiple,
                                                            'THERMAL');
                                                      }
                                                    },
                                                  );
                                                },
                                              ),
                                              SizedBox(width: DSizes.spaceBtwItems.w),
                                              CardOptionButton(
                                                height: 100.h,
                                                imagePath: 'assets/home/label.png',
                                                title: AppLocalizations.of(
                                                    GlobalContext.navigatorKey.currentContext!)!
                                                    .labelPrint,
                                                onTap: () {
                                                  //Navigator.pop(context);
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.thermalLabelDashboardScreen);
                                                },
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    );
                                  });
                                });
                              } else {
                                ip = await LocalData.getLocalData('ipForDot');
                                wifiName = await LocalData.getLocalData('wifiForDot');

                                if (ip == null || ip!.contains('0.0.0.0')) {
                                  PrimaryDialog.basicDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      tittle: AppLocalizations.of(context)!.notice,
                                      message: AppLocalizations.of(context)!.setIpForYourMachine,
                                      buttonTittle: AppLocalizations.of(context)!.oK,
                                      onPressedDiscard: () async {
                                        Navigator.of(context).pop();
                                      });

                                  return;
                                }
                                finding = false;
                                showActionButtons = false;

                                setState(() {});

                                ///Navigator.pushNamed(context, RouteNames.mainScreen);
                                Future.delayed(Duration(milliseconds: 300), () async {
                                  final globalContext = GlobalContext.navigatorKey.currentContext!;
                                  final baseProvider =
                                  Provider.of<BaseProvider>(globalContext, listen: false);

                                  final titleText =
                                      AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                          .dotPrinter;
                                  final titleStyle = TextStyle(fontSize: 14);

                                  await BluetoothConstants.connectedDevice?.disconnect();

                                  Future.delayed(Duration(milliseconds: 300), () {
                                    PrimaryBottomSheet.showBottomSheet(
                                      context: GlobalContext.navigatorKey.currentContext!,
                                      isDismissible: false,
                                      widget: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                                              SizedBox(width: 8),
                                              Text(ip.toString(), overflow: TextOverflow.ellipsis),
                                              SizedBox(width: 8),
                                              Text(
                                                  AppLocalizations.of(
                                                      GlobalContext.navigatorKey.currentContext!)!
                                                      .wiFi,
                                                  overflow: TextOverflow.ellipsis),
                                            ],
                                          ),
                                          SizedBox(height: DSizes.spaceBtwItems.h),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.mainScreen);
                                                },
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.arrow_back_ios,
                                                      color: Colors.black,
                                                      size: 20,
                                                    ),
                                                    Text(titleText, style: titleStyle),
                                                  ],
                                                ),
                                              ),
                                              buildAddAnotherDeviceButton(
                                                context: GlobalContext.navigatorKey.currentContext!,
                                                printerTitle: titleText,
                                                deviceKey: 'dotDevice',
                                                type: 'DOT',
                                                dashboardRoute: RouteNames.dotLabelDashboardScreen,
                                                baseProvider: baseProvider,
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: DSizes.spaceBtwItems.h,
                                          ),
                                          Row(
                                            children: [
                                              CardOptionButton(
                                                imagePath: 'assets/home/document.png',
                                                title: AppLocalizations.of(
                                                    GlobalContext.navigatorKey.currentContext!)!
                                                    .documentPrint,
                                                onTap: () {
                                                  // Navigator.pop(context);
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.mainScreen);
                                                  PrimaryBottomSheet.pickerBottomSheet(
                                                    context: GlobalContext.navigatorKey.currentContext!,
                                                    onPressed: (bool allowMultiple) async {
                                                      if (allowMultiple) {
                                                        baseProvider.selectMultipleDocument(
                                                            GlobalContext.navigatorKey.currentContext!,
                                                            'DOT');
                                                      } else {
                                                        await baseProvider.pickFile(
                                                            GlobalContext.navigatorKey.currentContext!,
                                                            allowMultiple,
                                                            'DOT');
                                                      }
                                                    },
                                                  );
                                                },
                                              ),
                                              SizedBox(width: DSizes.spaceBtwItems.w),
                                              CardOptionButton(
                                                height: 100.h,
                                                imagePath: 'assets/home/label.png',
                                                title: AppLocalizations.of(
                                                    GlobalContext.navigatorKey.currentContext!)!
                                                    .labelPrint,
                                                onTap: () {
                                                  //Navigator.pop(context);
                                                  Navigator.pushNamed(
                                                      GlobalContext.navigatorKey.currentContext!,
                                                      RouteNames.dotLabelDashboardScreen);
                                                },
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    );
                                  });
                                });
                              }
                            },
                            height: DSizes.buttonHeight,
                            tittle: AppLocalizations.of(context)!.skip,
                          ),
                        ),
                        SizedBox(width: DSizes.spaceBtwItems),
                        Expanded(
                          child: PrimaryButton(
                            onPressed: () async {
                              FlutterBluePlus.stopScan();

                              BluetoothConstants.connectedDevice?.disconnect();
                              scanSubscription?.cancel();

                              setState(() {
                                showActionButtons = false;
                                finding = true;
                              });

                              startDeviceSearch();
                            },
                            height: DSizes.buttonHeight,
                            tittleText: Text(AppLocalizations.of(context)!.refresh),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 40.h),
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.sp),
                        children: [
                          TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(
                              text:
                              '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.skipText}\n'),
                          TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(
                              text:
                              '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.refreshText}\n'),
                          TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(
                              text:
                              '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.inputIpText}\n'),
                          TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(
                              text:
                              '${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.printerIconText}\n'),
                          TextSpan(text: '• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(text: '${AppLocalizations.of(context)!.searchMessage}\n'),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showIPChangeDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.enterIp, style: Theme.of(context).textTheme.titleSmall),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    hintText: AppLocalizations.of(context)!.enterIp,
                  ),
                  validator: (value) {
                    final ipRegex = RegExp(
                        r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$');
                    if (value == null || value.isEmpty) return AppLocalizations.of(context)!.iPIsRequired;
                    if (!ipRegex.hasMatch(value)) return AppLocalizations.of(context)!.invalidIpFormat;
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Flexible(child: CancelButton(height: 44, tittle: AppLocalizations.of(context)!.cancel)),
                const SizedBox(width: 16),
                Flexible(
                  child: PrimaryButton(
                      height: 44,
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        if (widget.deviceName == 'thermalDevice') {
                          finding = false;
                          showActionButtons = false;
                          ip = nameController.text;

                          if (mounted) setState(() {});
                          await LocalData.saveLocalData('ipForDot', nameController.text);

                          final titleText = AppLocalizations.of(context)!.dotPrinter;
                          final titleStyle = TextStyle(fontSize: 14);

                          final baseProvider = Provider.of<BaseProvider>(context, listen: false);

                          Navigator.of(context).pop();

                          await BluetoothConstants.connectedDevice?.disconnect();

                          Future.delayed(Duration(milliseconds: 300), () {
                            PrimaryBottomSheet.showBottomSheet(
                              context: GlobalContext.navigatorKey.currentContext!,
                              isDismissible: false,
                              widget: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (wifiName != null)
                                        Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                                      SizedBox(width: 8),
                                      Text(nameController.text, overflow: TextOverflow.ellipsis),
                                      SizedBox(width: 8),
                                      Text(
                                          AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                              .wiFi,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                  SizedBox(height: DSizes.spaceBtwItems.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.mainScreen);
                                        },
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_back_ios,
                                              color: Colors.black,
                                              size: 20,
                                            ),
                                            Text(titleText, style: titleStyle),
                                          ],
                                        ),
                                      ),
                                      buildAddAnotherDeviceButton(
                                        context: GlobalContext.navigatorKey.currentContext!,
                                        printerTitle: titleText,
                                        deviceKey: 'thermalDevice',
                                        type: 'THERMAL',
                                        dashboardRoute: RouteNames.thermalLabelDashboardScreen,
                                        baseProvider: baseProvider,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: DSizes.spaceBtwItems.h),
                                  Row(
                                    children: [
                                      CardOptionButton(
                                        imagePath: 'assets/home/document.png',
                                        title:
                                        AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                            .documentPrint,
                                        onTap: () {
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.mainScreen);
                                          PrimaryBottomSheet.pickerBottomSheet(
                                            context: GlobalContext.navigatorKey.currentContext!,
                                            onPressed: (bool allowMultiple) async {
                                              if (allowMultiple) {
                                                baseProvider.selectMultipleDocument(
                                                    GlobalContext.navigatorKey.currentContext!, 'THERMAL');
                                              } else {
                                                await baseProvider.pickFile(
                                                    GlobalContext.navigatorKey.currentContext!,
                                                    allowMultiple,
                                                    'THERMAL');
                                              }
                                            },
                                          );
                                        },
                                      ),
                                      SizedBox(width: DSizes.spaceBtwItems.w),
                                      CardOptionButton(
                                        height: 100.h,
                                        imagePath: 'assets/home/label.png',
                                        title:
                                        AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                            .labelPrint,
                                        onTap: () {
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.thermalLabelDashboardScreen);
                                        },
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            );
                          });
                        } else {
                          finding = false;
                          showActionButtons = false;
                          ip = nameController.text;

                          if (mounted) setState(() {});
                          await LocalData.saveLocalData('ipForDot', nameController.text);

                          final titleText = AppLocalizations.of(context)!.dotPrinter;
                          final titleStyle = TextStyle(fontSize: 14);

                          final baseProvider = Provider.of<BaseProvider>(context, listen: false);

                          Navigator.of(context).pop();

                          await BluetoothConstants.connectedDevice?.disconnect();

                          Future.delayed(Duration(milliseconds: 300), () {
                            PrimaryBottomSheet.showBottomSheet(
                              context: GlobalContext.navigatorKey.currentContext!,
                              isDismissible: false,
                              widget: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (wifiName != null)
                                        Text(wifiName.toString(), overflow: TextOverflow.ellipsis),
                                      SizedBox(width: 8),
                                      Text(nameController.text, overflow: TextOverflow.ellipsis),
                                      SizedBox(width: 8),
                                      Text(
                                          AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                              .wiFi,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                  SizedBox(height: DSizes.spaceBtwItems.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.mainScreen);
                                        },
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_back_ios,
                                              color: Colors.black,
                                              size: 20,
                                            ),
                                            Text(titleText, style: titleStyle),
                                          ],
                                        ),
                                      ),
                                      buildAddAnotherDeviceButton(
                                        context: GlobalContext.navigatorKey.currentContext!,
                                        printerTitle: titleText,
                                        deviceKey: 'dotDevice',
                                        type: 'DOT',
                                        dashboardRoute: RouteNames.dotLabelDashboardScreen,
                                        baseProvider: baseProvider,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: DSizes.spaceBtwItems.h),
                                  Row(
                                    children: [
                                      CardOptionButton(
                                        imagePath: 'assets/home/document.png',
                                        title:
                                        AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                            .documentPrint,
                                        onTap: () {
                                          // Navigator.pop(context);
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.mainScreen);
                                          PrimaryBottomSheet.pickerBottomSheet(
                                            context: GlobalContext.navigatorKey.currentContext!,
                                            onPressed: (bool allowMultiple) async {
                                              if (allowMultiple) {
                                                baseProvider.selectMultipleDocument(
                                                    GlobalContext.navigatorKey.currentContext!, 'DOT');
                                              } else {
                                                await baseProvider.pickFile(
                                                    GlobalContext.navigatorKey.currentContext!,
                                                    allowMultiple,
                                                    'DOT');
                                              }
                                            },
                                          );
                                        },
                                      ),
                                      SizedBox(width: DSizes.spaceBtwItems.w),
                                      CardOptionButton(
                                        height: 100.h,
                                        imagePath: 'assets/home/label.png',
                                        title:
                                        AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!
                                            .labelPrint,
                                        onTap: () {
                                          //Navigator.pop(context);
                                          Navigator.pushNamed(GlobalContext.navigatorKey.currentContext!,
                                              RouteNames.dotLabelDashboardScreen);
                                        },
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            );
                          });
                        }
                      },
                      tittleText: Text(AppLocalizations.of(context)!.set)),
                )
              ],
            )
          ],
        );
      },
    );
  }
}