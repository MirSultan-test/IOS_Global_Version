import 'dart:io';
import 'package:com.grozziie.printer/features/base_section/view/widgets/search_ip.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/widget.dart';
import 'package:com.grozziie.printer/features/power_bank/connect_device_2_power.dart';
import 'package:com.grozziie.printer/features/power_bank/power_main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../attendance_machine/att_bt_main.dart';
import '../../../../attendance_machine/att_main.dart';
import '../../../../attendance_machine/connect_device.dart';
import '../../../../attendance_machine/connect_device_2.dart';
import '../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../common_function/function/bluetooth_handler.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../utility/url_launcher/url_launcher.dart';
import '../../../auto_chatboot/global_chat_head.dart';
import '../../../auto_chatboot/global_state.dart';
import '../../../face_attendance_features/database/OvertimeEmployeeDatabase.dart';
import '../../../face_attendance_features/database/admin_as_employee_database.dart';
import '../../../face_attendance_features/database/all_admin_database.dart';
import '../../../face_attendance_features/database/all_attendance_database.dart';
import '../../../face_attendance_features/database/currentEmployeeattendance_database.dart';
import '../../../face_attendance_features/database/currentemployeedatabase.dart';
import '../../../face_attendance_features/database/dept_designation_database.dart';
import '../../../face_attendance_features/database/device_database.dart';
import '../../../face_attendance_features/database/facedatabasehelper.dart';
import '../../../face_attendance_features/database/leave_application_database.dart';
import '../../../face_attendance_features/database/notification_db_helper.dart';
import '../../../face_attendance_features/database/task_database.dart';
import '../../../face_attendance_features/database/userdatabase.dart';
import '../../../face_attendance_features/localData/face_localdata.dart';
import '../../../face_attendance_features/models/employee.dart';
import '../../../face_attendance_features/models/leave_application.dart';
import '../../../face_attendance_features/models/phonelog.dart';
import '../../../face_attendance_features/provider/admin_management_provider.dart';
import '../../../face_attendance_features/provider/admin_navigation_provider.dart';
import '../../../face_attendance_features/provider/daily_attendance_provider.dart';
import '../../../face_attendance_features/provider/device_management_provider.dart';
import '../../../face_attendance_features/provider/employee_attendance_provider.dart';
import '../../../face_attendance_features/provider/employee_navigation_provider.dart';
import '../../../face_attendance_features/provider/employee_provider.dart';
import '../../../face_attendance_features/provider/employee_side_leave_provider.dart';
import '../../../face_attendance_features/provider/home_page_provider.dart';
import '../../../face_attendance_features/provider/leave_application_provider.dart';
import '../../../face_attendance_features/provider/sub_admin_provider.dart';
import '../../../face_attendance_features/provider/task_provider.dart';
import '../../../face_attendance_features/provider/time_provider.dart';
import '../../../face_attendance_features/services/admin_login_service.dart';
import '../../../face_attendance_features/services/employee_api_service.dart';
import '../../../face_attendance_features/services/isolate_service.dart';
import '../../../face_attendance_features/views/admin_features/navigation_features/admin_navigation_page.dart';
import '../../../face_attendance_features/views/employee_features/navigation_features/employee_navigation_page.dart';
import '../../../face_attendance_features/views/qr_scanner_features/connect_device_manual_face_attendance.dart';
import '../../../face_attendance_features/views/qr_scanner_features/connect_device_manual_face_attendance2.dart';
import '../../../face_attendance_features/views/qr_scanner_features/connect_device_manual_face_attendance_factory.dart';
import '../../../face_attendance_features/views/qr_scanner_features/connect_device_with_qr_face_attendance.dart';
import '../../../face_attendance_features/views/qr_scanner_features/connect_device_with_qr_face_attendance_factory.dart';
import '../../../face_attendance_features/views/qr_scanner_features/qr_scanner_page_employee.dart';
import '../../../power_bank/connect_device_power.dart';
import '../../../../attendance_machine/connect_device.dart';
import '../../../../utility/url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../attendance_machine/connect_device_2.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/features/base_section/provider/base_provider.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/common_function/style/button/card_option_button.dart';
import '../../../smart_dot_printer/connect_device_2_SDot.dart';
import '../../../smart_dot_printer/connect_device_SDot.dart';
import '../../../smart_dot_printer/s_dot_main.dart';

class MenuOption extends StatefulWidget {
  MenuOption({super.key});

  @override
  State<MenuOption> createState() => _MenuOptionState();
}

class _MenuOptionState extends State<MenuOption> {
  final TextEditingController ipController = TextEditingController();
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    // TODO: implement initState
    timeInitialize();
    setIpController();
    super.initState();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void timeInitialize() async {
    await Provider.of<TimeProvider>(context, listen: false).initialize();
  }

  void setIpController() {
    if (FaceLocalData.apiBase.isNotEmpty) {
      ipController.text = FaceLocalData.apiBase.substring(7, FaceLocalData.apiBase.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 236.h,
      child: Consumer<BaseProvider>(builder: (context, baseProvider, child) {
        return Column(
          children: [
            SizedBox(
              height: 218.h,
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(height: 2.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          /// get start section
                          CardOptionButton(
                            imagePath: 'assets/home/start.png',
                            title: AppLocalizations.of(context)!.getStarted,
                            onTap: () async {
                              // await DUrlLauncherHelper.launchWebsite(
                              //     "https://www.wowomart.com/pages/apps-helps",
                              //     mode: LaunchMode.inAppBrowserView);

                              await DUrlLauncherHelper.launchWebsite("https://printernoble.com/appshelp/",
                                  mode: LaunchMode.inAppBrowserView);
                            },
                          ),

                          /// thermal option section
                          CardOptionButton(
                            useSvg: true,
                            svgPaths: [
                              'assets/icons/thermal_new.svg',
                              'assets/icons/thermal_old.svg',
                            ],
                            title: AppLocalizations.of(context)!.thermalPrinter,
                            onTap: () {
                              BluetoothHandler.checkBluetoothPermission(
                                onBluetoothOn: () async {
                                  /*final baseProvider = Provider.of<BaseProvider>(context, listen: false);
                              final hasDevice = await LocalData.getLocalData<String>('thermalDevice') != null;
                              final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');
                              await BluetoothConstants.connectedDevice?.disconnect();

                              if (hasDevice) {
                                PrimaryBottomSheet.showBottomSheet(
                                  isDismissible: false,
                                  context: context,
                                  widget: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(bluetoothName.toString()),
                                          Text(AppLocalizations.of(context)!.bluetooth),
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
                                      buildBottomSheetOptions(
                                        context: context,
                                        type: 'THERMAL',
                                        dashboardRoute: RouteNames.thermalLabelDashboardScreen,
                                        baseProvider: baseProvider,
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                PrimaryBottomSheet.showBottomSheet(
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
                                );
                              }*/

                                  final baseProvider = Provider.of<BaseProvider>(context, listen: false);
                                  final hasDevice = await LocalData.getLocalData<String>('thermalDevice') != null;
                                  final checkConnectivity =
                                      await LocalData.getLocalData<String>('isCheckWifiBluetoothSectionForThermal');

                                  final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');

                                  await BluetoothConstants.connectedDevice?.disconnect();

                                  if (hasDevice) {
                                    if (checkConnectivity == "Wifi") {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => SearchIp(
                                                    deviceName: 'thermalDevice',
                                                  )));
                                    } else if (checkConnectivity == "Bluetooth") {
                                      PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        isDismissible: false,
                                        widget: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(bluetoothName.toString()),
                                                Text(AppLocalizations.of(context)!.bluetooth),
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
                                            Row(
                                              children: [
                                                CardOptionButton(
                                                  imagePath: 'assets/home/document.png',
                                                  title: AppLocalizations.of(context)!.documentPrint,
                                                  onTap: () {
                                                    // Navigator.pop(context);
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
                                    } else {
                                      PrimaryBottomSheet.showBottomSheet(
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
                                      );
                                    }
                                  } else {
                                    PrimaryBottomSheet.showBottomSheet(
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
                                    );
                                  }
                                },
                              );
                            },
                          ),

                          /// dot option section
                          CardOptionButton(
                            imagePath: 'assets/home/dot.png',
                            title: AppLocalizations.of(context)!.dotPrinter,
                            onTap: () async {
                              BluetoothHandler.checkBluetoothPermission(
                                onBluetoothOn: () async {
                                  currentModule.value = ModuleType.dot;
                                  /*f (!GlobalChatHead.isShowing) {
                                    GlobalChatHead.show(context);
                                  } else {
                                    GlobalChatHead.refresh(); // update icon only
                                  }*/
                                  final baseProvider = Provider.of<BaseProvider>(context, listen: false);
                                  final hasDevice = await LocalData.getLocalData<String>('dotDevice') != null;
                                  final checkConnectivity = await LocalData.getLocalData<String>('isCheckWifiBluetoothSection');

                                  final bluetoothName = await LocalData.getLocalData<String>('dotDeviceName');

                                  await BluetoothConstants.connectedDevice?.disconnect();

                                  if (hasDevice) {
                                    if (checkConnectivity == "Wifi") {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => SearchIp(
                                                    deviceName: 'dotDevice',
                                                  )));
                                    } else if (checkConnectivity == "Bluetooth") {
                                      PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        isDismissible: false,
                                        widget: Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(bluetoothName.toString()),
                                                Text(AppLocalizations.of(context)!.bluetooth),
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
                                                    // Navigator.pop(context);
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
                                    } else {
                                      PrimaryBottomSheet.showBottomSheet(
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
                                    }
                                  } else {
                                    PrimaryBottomSheet.showBottomSheet(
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
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      Spacer(),

                      /// second Option Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          /// attendance section
                          CardOptionButton(
                            imagePath: 'assets/home/attendance.png',
                            title: AppLocalizations.of(context)!.attendanceMachine,
                            onTap: () {
                              currentModule.value = ModuleType.attendance;
                              /*if (!GlobalChatHead.isShowing) {
                                GlobalChatHead.show(context);
                              } else {
                                GlobalChatHead.refresh(); // update icon only
                              }
*/
                              PrimaryBottomSheet.showBottomSheet(
                                height: MediaQuery.of(context).size.height * 0.8,
                                context: context,
                                bottomTitle: Text(
                                  AppLocalizations.of(context)!.attendanceMachine,
                                ),
                                widget: FutureBuilder<List<Map<String, dynamic>>>(
                                  future: Provider.of<ProductRepository>(context, listen: false).fetchAttModels(),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const CircularProgressIndicator();
                                    }

                                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "${AppLocalizations.of(context)!.noDataFound}\nT${AppLocalizations.of(context)!.tryAgain}",
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 10),
                                          ],
                                        ),
                                      );
                                    }

                                    final models = snapshot.data!;

                                    print(models.toString());
                                    return Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: models.map((model) {
                                        final isBT = model['versionCategory'] == 'Bluetooth';
                                        final title = model['modelName'];
                                        return CardOptionButton(
                                          imagePath: isBT ? 'assets/icons/attblue.png' : 'assets/icons/attnull.png',
                                          title: title,
                                          onTap: () async {
                                            final sliderFlag = model['sliderImageMark'] ?? "A9999";
                                            await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);

                                            if (model['modelName'] == "M880UT") {
                                              await LocalData.saveLocalData<bool>('usaModel', true);
                                              LocalData.usaModel = true;
                                            } else {
                                              await LocalData.saveLocalData<bool>('usaModel', false);
                                              LocalData.usaModel = false;
                                            }

                                            if (isBT) {
                                              BluetoothHandler.checkBluetoothPermission(
                                                onBluetoothOn: () async {
                                                  Navigator.pop(context);
                                                  BluetoothConstants.isConnectedAttendance
                                                      ? Navigator.push(
                                                          context,
                                                          MaterialPageRoute(builder: (_) => const AttBtMain()),
                                                        )
                                                      : PrimaryBottomSheet.showBottomSheet(
                                                          context: context,
                                                          widget: Builder(
                                                            builder: (innerContext) => Row(
                                                              children: [
                                                                CardOptionButton(
                                                                  imagePath: 'assets/home/scan.png',
                                                                  title: AppLocalizations.of(context)!.qrCode,
                                                                  onTap: () {
                                                                    Navigator.pop(innerContext);
                                                                    Navigator.push(
                                                                      innerContext,
                                                                      MaterialPageRoute(
                                                                        builder: (_) => const ConnectDevice2(),
                                                                      ),
                                                                    );
                                                                  },
                                                                ),
                                                                SizedBox(width: DSizes.spaceBtwItems.w),
                                                                CardOptionButton(
                                                                  height: 100.h,
                                                                  imagePath: 'assets/home/input.png',
                                                                  title: AppLocalizations.of(context)!.search,
                                                                  onTap: () {
                                                                    Navigator.pop(innerContext);
                                                                    Navigator.push(
                                                                      innerContext,
                                                                      MaterialPageRoute(
                                                                        builder: (_) => const ConnectDevice(),
                                                                      ),
                                                                    );
                                                                  },
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                },
                                              );
                                            } else {
                                              Navigator.pop(context);
                                              isBluetooth = false;
                                              BluetoothConstants.isConnectedAttendance = false;
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => const AttMain(),
                                                ),
                                              );
                                            }
                                          },
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              );
                            },
                          ),

                          CardOptionButton(
                            imagePath: 'assets/icons/online_printer.png',
                            title: AppLocalizations.of(context)!.onlinePrinter,
                            onTap: () {

                              final productRepository = Provider.of<ProductRepository>(context, listen: false);
                              productRepository.fetchOnlinePrinterModelForNative().then((models) async {
                                if (models.isNotEmpty) {
                                  final sliderFlag = models.first['sliderImageMark'] ?? 'A9999';
                                  await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);
                                  productRepository.getSliderImage();
                                }
                              });
                              currentModule.value = ModuleType.onlinePrinter;



                              /*if (!GlobalChatHead.isShowing) {
                                GlobalChatHead.show(context);
                              } else {
                                GlobalChatHead.refresh(); // update icon only
                              }*/
                              Navigator.pushNamed(context, RouteNames.onlinePrinterMain);
                            },
                          ),

                          /// face Attn section
                          CardOptionButton(
                            imagePath: DIcons.face_at_machine_png,
                            title: '${AppLocalizations.of(context)!.faceRecognition}',
                            onTap: () async {
                              final productRepository = Provider.of<ProductRepository>(context, listen: false);
                              productRepository.fetchFaceAtttendanceModelForNative().then((models) async {
                                if (models.isNotEmpty) {
                                  final sliderFlag = models.first['sliderImageMark'] ?? 'A9999';
                                  await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);
                                  productRepository.getSliderImage();
                                }
                              });
                              BluetoothHandler.checkBluetoothPermission(
                                onBluetoothOn: () async {
                                  currentModule.value = ModuleType.faceAttendance;
                                  /*if (!GlobalChatHead.isShowing) {
                                    GlobalChatHead.show(context);
                                  } else {
                                    GlobalChatHead.refresh(); // update icon only
                                  }*/
                                  await LocalData.initDataToVariable();
                                  if (FaceLocalData.adminRemember) {
                                    // await LocalData.initDataToVariable();
                                    final adminDatabase = AdminDatabase();
                                    final admins = await adminDatabase.getCurrentAdmin();
                                    if (admins.isEmpty) {
                                      await resetFullData();
                                      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseClickAgain}");
                                      return;
                                    } else {
                                      bool foundMatch = false;
                                      for (var admin in admins) {
                                        if (admin.email?.toLowerCase() == LocalData.userEmail.toLowerCase()) {
                                          foundMatch = true;
                                          break;
                                        }
                                      }
                                      if (!foundMatch) {
                                        await resetFullData();
                                        DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseClickAgain}");
                                        return;
                                      }
                                    }
                                    // fullScreenBlurLoadingDialog(context);
                                    JustpushToAdminNavigationPage(context);
                                  } else if (FaceLocalData.employeeRemember) {
                                    final prefs = await SharedPreferences.getInstance();
                                    // fullScreenBlurLoadingDialog(context);
                                    print('employeeEmail: ${FaceLocalData.employeeEmail}');
                                    print('local Email : ${LocalData.userEmail}');
                                    print('pref : ${prefs.getString('userEmail')}');
                                    LocalData.userEmail = prefs.getString('userEmail') ?? "";
                                    if (FaceLocalData.employeeEmail.toLowerCase() != LocalData.userEmail.toLowerCase()) {
                                      await resetFullData();
                                      DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseClickAgain}");
                                      return;
                                    }

                                    JustpushToEmployeeNavigationPage(context);
                                  } else {
                                    PrimaryBottomSheet.showBottomSheet(
                                      context: context,
                                      bottomTitle: Text("${AppLocalizations.of(context)!.faceRecognitionMachine}",
                                          style: Theme.of(context).textTheme.titleLarge),
                                      widget: Row(
                                        children: [
                                          CardOptionButton(
                                            imagePath: DIcons.face_at_machine_png,
                                            title: '${AppLocalizations.of(context)!.admin}',
                                            onTap: () async {
                                              final dbHelper = faceDatabaseHelper();
                                              await takeAllPermissions();

                                              Navigator.pop(context);

                                              if (FaceLocalData.apiBase.isEmpty) {
                                                DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.apiNotSet}");
                                                return;
                                              }

                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.loading}');
                                              });

                                              // print('email: ${LocalData.userEmail}');
                                              String email = LocalData.userEmail;
                                              SharedPreferences prefs = await SharedPreferences.getInstance();
                                              // LocalData.userEmail = await prefs.getString('userEmail')??"";
                                              print('email: ${LocalData.userEmail}');

                                              await LocalData.initDataToVariable();

                                              print('after email : ${LocalData.userEmail}');

                                              final bool? emailExists = await checkEmailExists(LocalData.userEmail);
                                              print('connect1');

                                              if (emailExists != null && emailExists) {
                                                print('connect2');

                                                // Go to Home Page if email is registered

                                                try {
                                                  await SaveLocalData(LocalData.userEmail);
                                                } catch (e) {
                                                  await JumpToConnectionBottomSheet();
                                                  return;
                                                }

                                                await LocalData.initDataToVariable();
                                                // startDataSync(email);
                                                await dbHelper.ensureMacIdInitialized(FaceLocalData.adminMacId);
                                                await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);

                                                await pushToAdminNavigationPage(context);

                                                return;
                                              }

                                              if (emailExists == null) {
                                                DSnackBar.errorSnackBar(
                                                    title: "${AppLocalizations.of(context)!.somethingWentWrong}");
                                                Navigator.pop(context);
                                                return;
                                              }
                                              print('connect3');

                                              // Continue with device connection if
                                              // email is NOT registered
                                              await Future.delayed(Duration(milliseconds: 10));
                                              Navigator.pop(context);
                                              print('isConnectedmydevice: ${BluetoothConstants.isConnected}');
                                              BluetoothHandler.checkBluetoothPermission(
                                                onBluetoothOn: () {
                                                  PrimaryBottomSheet.showBottomSheet(
                                                    context: context,
                                                    widget: Row(
                                                      children: [
                                                        CardOptionButton(
                                                          height: 100.h,
                                                          imagePath: 'assets/home/scan.png',
                                                          title: AppLocalizations.of(context)!.qrCode,
                                                          onTap: () {
                                                            Navigator.pop(context);
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (_) => ConnectDeviceWithQrFaceAttendance(),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                        SizedBox(width: DSizes.spaceBtwItems.w),
                                                        CardOptionButton(
                                                          height: 100.h,
                                                          imagePath: 'assets/home/input.png',
                                                          title: AppLocalizations.of(context)!.search,
                                                          onTap: () {
                                                            print('test:click');
                                                            Navigator.pop(context);
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (_) => ConnectDeviceManualFaceAttendance(),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                          ),
                                          const SizedBox(width: DSizes.spaceBtwItems),
                                          CardOptionButton(
                                            imagePath: DIcons.face_at_machine_png,
                                            title: '${AppLocalizations.of(context)!.employee}',
                                            onTap: () async {
                                              // print('after email : ${LocalData.userEmail}');
                                              Navigator.pop(context); // Closes the bottom sheet or previous dialog

                                              if (FaceLocalData.apiBase.isEmpty) {
                                                DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.apiNotSet}");
                                                return;
                                              }

                                              await takeAllPermissions();
                                              // Show loading
                                              await Provider.of<TimeProvider>(context, listen: false).initialize();

                                              // fullScreenBlurLoadingDialog(context);
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.loading}');
                                              });

                                              try {
                                                final result = await check_Api_For_Already_Login_And_Download_And_SetEmployee(
                                                    context, LocalData.userEmail);

                                                if (result == true) {
                                                  final dbHelper = faceDatabaseHelper();
                                                  // print('result: $result');

                                                  // 1. Initialize time and set selected date
                                                  final timeProvider = Provider.of<TimeProvider>(context, listen: false);
                                                  await timeProvider.initialize();

                                                  final dAProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
                                                  dAProvider.updateSelectedDate(timeProvider.currentDateTime);

                                                  // 2. Load employee data
                                                  final eaProvider =
                                                      Provider.of<EmployeeAttendanceProvider>(context, listen: false);
                                                  print('result:1');
                                                  await eaProvider.loadEmployee();
                                                  print('result:2');

                                                  // 3. Set navigation index
                                                  Provider.of<EmployeeNavigationProvider>(context, listen: false).setIndex(0);

                                                  // 4. Save employee ID/device ID locally
                                                  final employeeId = eaProvider.employee?.employeeId ?? '';
                                                  await LocalData.saveLocalData<String>("faceAttendanceEmployeeId", employeeId);
                                                  LocalData.faceAttendanceEmployeeId = employeeId;

                                                  await LocalData.saveLocalData<String>(
                                                      "faceAttendanceEmployeeDeviceId", employeeId);
                                                  LocalData.faceAttendanceEmployeeDeviceId = employeeId;

                                                  // 5. Save face-related local data
                                                  final emp = eaProvider.employee!;
                                                  FaceLocalData.employeeRemember = true;
                                                  FaceLocalData.employeeId = emp.employeeId;
                                                  FaceLocalData.employeeName = emp.name!.split("<").first;
                                                  FaceLocalData.employeeMacId = emp.macAddress!;
                                                  FaceLocalData.employeeDepartment = emp.department!;
                                                  FaceLocalData.employeeEmail = LocalData.userEmail;
                                                  await dbHelper.ensureMacIdInitialized(FaceLocalData.employeeMacId);
                                                  await AllAttendanceDatabase()
                                                      .ensureMacIdInitialized(FaceLocalData.employeeMacId);

                                                  await FaceLocalData.saveEmployeeData();
                                                  await eaProvider.loadAttendance(context, macId: FaceLocalData.employeeMacId);
                                                  // 6. Fetch employee leave data
                                                  final leaveProvider =
                                                      Provider.of<EmployeeSideLeaveProvider>(context, listen: false);
                                                  await leaveProvider.fetchLeaveForEmployee(
                                                    employeeId: FaceLocalData.employeeId,
                                                    deviceMAC: FaceLocalData.employeeMacId,
                                                  );

                                                  // 7. Load leave applications (if needed)
                                                  final epProvider = Provider.of<EmployeeProvider>(context, listen: false);
                                                  await epProvider.loadProfiles(
                                                      fromAdminNavigation: false, macId: FaceLocalData.employeeMacId);
                                                  await Future.delayed(const Duration(milliseconds: 100)); // Only keep if needed

                                                  final lAProvider =
                                                      Provider.of<LeaveApplicationProvider>(context, listen: false);
                                                  await lAProvider.getAllApplication(FaceLocalData.employeeMacId);

                                                  final taskProvider = await Provider.of<TaskProvider>(context, listen: false);
                                                  await taskProvider.fetchAllTasksFromServer(FaceLocalData.employeeMacId);
                                                  await taskProvider.getDepartmentWiseTask(
                                                      FaceLocalData.employeeDepartment, context);
                                                  await taskProvider.fetchTasksForEmployee(FaceLocalData.employeeId);

                                                  // 8. Navigate
                                                  Navigator.pop(context);
                                                  await Future.delayed(const Duration(milliseconds: 100)); // Optional

                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(builder: (_) => EmployeeNavigationPage()),
                                                  );

                                                  print('debug: 3');
                                                } else if (result == false) {
                                                  Navigator.pop(context); // Remove loading
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(builder: (_) => QRScannerPageEmployee()),
                                                  );
                                                } else {
                                                  // Do nothing or show error, but remove loading
                                                  Navigator.pop(context); // Remove loading
                                                }
                                              } catch (e) {
                                                Navigator.pop(context); // Remove loading if an error occurs
                                                print("Error: $e");
                                              }
                                            },
                                          ),
                                          // const SizedBox(width: DSizes.spaceBtwItems),
                                          // CardOptionButton(
                                          //   imagePath: DIcons.face_att,
                                          //   title: 'SET IP',
                                          //   onTap: () async {
                                          //     showIpInputDialog(context, (ip) {
                                          //       print('IP Address Entered: $ip');
                                          //       // You can now use or save this IP
                                          //       FaceLocalData.apiBase = 'http://$ip';
                                          //       FaceLocalData.webSocket = 'ws://$ip/ws';
                                          //       FaceLocalData.saveApiData();
                                          //     });
                                          //   },
                                          // ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                          /*///smart dot printer
                          CardOptionButton(
                            imagePath: 'assets/home/smartDot.png',
                            title: AppLocalizations.of(context)!.snartDotPrinter,
                            onTap: () async {
                              final models =
                                  await Provider.of<ProductRepository>(context, listen: false).fetchSmartDotModelForNative();
                              if (models.isNotEmpty) {
                                final sliderFlag = models.first['sliderImageMark'] ?? "A9999";
                                await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);
                              }
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                await LocalData.getLocalData<String>('sDotDevice') != null
                                    ? Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => SDotMain(),
                                        ))
                                    : PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        bottomTitle: Text(AppLocalizations.of(context)!.snartDotPrinter),
                                        widget: Row(
                                          children: [
                                            CardOptionButton(
                                              imagePath: 'assets/home/scan.png',
                                              title: AppLocalizations.of(context)!.scan,
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => const ConnectDevice2SDot(), // Manual Scan
                                                  ),
                                                );
                                              },
                                            ),
                                            SizedBox(width: DSizes.spaceBtwItems.w),
                                            CardOptionButton(
                                              height: 100.h,
                                              imagePath: 'assets/home/input.png',
                                              title: AppLocalizations.of(context)!.connectManually,
                                              onTap: () async {
                                                await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => const ConnectDeviceSDot(), // Manual Scan
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                              });
                            },
                          ),*/
                        ],
                      ),
                      SizedBox(height: 2.h),
                    ],
                  ),

                  /// 3rd option
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(height: 5.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          /// PowerBank section
                          CardOptionButton(
                            imagePath: 'assets/home/powerBank.png',
                            title: AppLocalizations.of(context)!.powerBank,
                            onTap: () async {
                              /*urrentModule.value = ModuleType.powerBank;
                              if (!GlobalChatHead.isShowing) {
                                GlobalChatHead.show(context);
                              } else {
                                GlobalChatHead.refresh(); // update icon only
                              }*/
                              final models =
                                  await Provider.of<ProductRepository>(context, listen: false).fetchPowerBankModelForNative();
                              if (models.isNotEmpty) {
                                final sliderFlag = models.first['sliderImageMark'] ?? "A9999";
                                await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);
                              }
                              BluetoothHandler.checkBluetoothPermission(onBluetoothOn: () async {
                                await LocalData.getLocalData<String>('savedPasswordPower') != null
                                    ? Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PowerMain(),
                                        ))
                                    : PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        bottomTitle: Text(AppLocalizations.of(context)!.powerBank),
                                        widget: Row(
                                          children: [
                                            CardOptionButton(
                                              imagePath: 'assets/home/scan.png',
                                              title: AppLocalizations.of(context)!.qrCode,
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => const ConnectDevice2Power(), // Manual Scan
                                                  ),
                                                );
                                              },
                                            ),
                                            SizedBox(width: DSizes.spaceBtwItems.w),
                                            CardOptionButton(
                                              height: 100.h,
                                              imagePath: 'assets/home/input.png',
                                              title: AppLocalizations.of(context)!.search,
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => const ConnectDevicePower(), // Manual Scan
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                              });
                            },
                          ),

                          CardOptionButton(
                            imagePath: 'assets/home/videos.png',
                            title: AppLocalizations.of(context)!.videos,
                            onTap: () {
                              Navigator.pushNamed(context, RouteNames.videoScreen);
                            },
                          ),
                          Opacity(
                            opacity: 0,
                            child: CardOptionButton(
                              imagePath: 'assets/home/videos.png',
                              title: '',
                              onTap: () {},
                            ),
                          ),
                          if (FaceLocalData.factoryFeature) ...[
                            SizedBox(
                              width: 32.w,
                            ),
                            CardOptionButton(
                              imagePath: DIcons.setTime_and_reset,
                              title: "${AppLocalizations.of(context)!.setTimeAndResetDevice}",
                              onTap: () {
                                BluetoothHandler.checkBluetoothPermission(
                                  onBluetoothOn: () async {
                                    await takeAllPermissions();
                                    BluetoothHandler.checkBluetoothPermission(
                                      onBluetoothOn: () {
                                        PrimaryBottomSheet.showBottomSheet(
                                          context: context,
                                          widget: Row(
                                            children: [
                                              CardOptionButton(
                                                height: 100.h,
                                                imagePath: 'assets/home/scan.png',
                                                title: AppLocalizations.of(context)!.qrCode,
                                                onTap: () {
                                                  Navigator.pop(context);
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => ConnectDeviceWithQrFaceAttendanceFactory(),
                                                    ),
                                                  );
                                                },
                                              ),
                                              SizedBox(width: DSizes.spaceBtwItems.w),
                                              CardOptionButton(
                                                height: 100.h,
                                                imagePath: 'assets/home/input.png',
                                                title: AppLocalizations.of(context)!.search,
                                                onTap: () {
                                                  print('test:click');
                                                  Navigator.pop(context);
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => ConnectDeviceManualFaceAttendanceFactory(),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ]
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Spacer(),

            /// Dot Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(2, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 10 : 8,
                  height: _currentPage == index ? 10 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? DColors.primary : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  Future<void> JumpToConnectionBottomSheet() async {
    await Future.delayed(Duration(milliseconds: 10));
    Navigator.pop(context);
    print('isConnectedmydevice: ${BluetoothConstants.isConnected}');
    BluetoothHandler.checkBluetoothPermission(
      onBluetoothOn: () {
        PrimaryBottomSheet.showBottomSheet(
          context: context,
          widget: Row(
            children: [
              CardOptionButton(
                imagePath: 'assets/home/scan.png',
                title: AppLocalizations.of(context)!.qrCode,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConnectDeviceWithQrFaceAttendance(),
                    ),
                  );
                },
              ),
              SizedBox(width: DSizes.spaceBtwItems.w),
              CardOptionButton(
                height: 100.h,
                imagePath: 'assets/home/input.png',
                title: AppLocalizations.of(context)!.search,
                onTap: () {
                  print('click:Moon');
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConnectDeviceManualFaceAttendance(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> resetFullData() async {
    final employeeNotificaitonProvider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    final adminNotificaitonProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
    final subAdminProvider = Provider.of<SubAdminProvider>(context, listen: false);
    // final currentEmployeeAtDatabase = CurrentEmployeeAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final dptDatabase = DeptDesignationDatabase();
    final deviceDatabase = DeviceDatabase();
    final databaseHelper = faceDatabaseHelper();
    final notiDbHelper = NotificationDbHelper();
    final uDatabase = UserDatabase();
    final adminAsEmployeeDatabase = AdminAsEmployeeDatabase();
    // final taskHelper = TaskDatabase();
    final overtimeHelper = OvertimeEmployeeDatabase();
    final allAttendanceHelper = AllAttendanceDatabase();
    final adminHelper = AdminDatabase();

    // await currentEmployeeAtDatabase.clearAttendanceTable();
    await databaseHelper.deleteAllMacIdsData();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    await adminAsEmployeeDatabase.clearEmployeeAsAdmin();
    // await taskHelper.clearAll();
    await overtimeHelper.clear();
    await allAttendanceHelper.clearAllAttendanceTables();
    await FaceLocalData.resetAll();
    await adminHelper.clearAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
    await dptDatabase.clearAllData();
    employeeNotificaitonProvider.disconnectNotificationSocket();
    adminNotificaitonProvider.disconnectNotificationSocket();
    subAdminProvider.SetAllTruePermissions();
    await FaceLocalData.initialize();
    await LocalData.initDataToVariable();
  }

  Future<bool?> check_Api_For_Already_Login_And_Download_And_SetEmployee(BuildContext context, String userEmail) async {
    final employeeApiService = EmployeeApiService();
    final PhoneLog? phoneLog = await employeeApiService.checkPhoneLog(context, userEmail);
    final provider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    if (phoneLog == null) {
      return null;
    } else if (!phoneLog.valid) {
      return false;
    } else {
      Employee? employee = await employeeApiService.fetchEmployeeById(deviceMac: phoneLog.deviceMAC, employeeId: phoneLog.empId);
      await provider.setEmployee(employee!);
      await Future.delayed(Duration(milliseconds: 100));

      return true;
    }
  }

  void fullScreenBlurLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> loadEmployee_and_attendanceData() async {
    final provider = Provider.of<EmployeeAttendanceProvider>(context, listen: false);
    final empProvider = Provider.of<EmployeeProvider>(context, listen: false);
    if (provider.employee == null) {
      await provider.setEmployeeFromLocalData();
      provider.loadAttendanceData();
    }
    empProvider.loadProfiles(fromAdminNavigation: false, macId: provider.employee!.macAddress!);
  }

  Future<void> JustpushToEmployeeNavigationPage(BuildContext context) async {
    print('just push to employee navigation page');
    await loadEmployee_and_attendanceData();

    print('just push to employee navigation page after load employee');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EmployeeNavigationPage()),
      );
    });
  }

  Future<void> pushToAdminNavigationPage(BuildContext context) async {
    int sickLeave = 0;
    int casualLeave = 0;
    int annualLeave = 0;
    int maternityLeave = 0;
    int paternityLeave = 0;
    int bereavementLeave = 0;
    int marriageLeave = 0;
    int compensatoryLeave = 0;
    int unpaidLeave = 0;
    int studyLeave = 0;
    int emergencyLeave = 0;
    int publicHoliday = 0;
    int adoptionLeave = 0;
    int parentalLeave = 0;
    int religiousLeave = 0;
    int earnedLeave = 0;
    int otherLeave = 0;

    final sickKeywords = ['sick', 'sick leave'];
    final casualKeywords = ['casual', 'casual leave'];
    final annualKeywords = ['annual', 'annual leave'];
    final maternityKeywords = ['maternity', 'maternity leave'];
    final paternityKeywords = ['paternity', 'paternity leave'];
    final bereavementKeywords = ['bereavement', 'bereavement leave'];
    final marriageKeywords = ['marriage', 'marriage leave'];
    final compensatoryKeywords = ['compensatory', 'compensatory leave'];
    final unpaidKeywords = ['unpaid', 'unpaid leave'];
    final studyKeywords = ['study', 'study leave'];
    final emergencyKeywords = ['emergency', 'emergency leave'];
    final publicHolidayKeywords = ['public holiday'];
    final adoptionKeywords = ['adoption', 'adoption leave'];
    final parentalKeywords = ['parental', 'parental leave'];
    final earnKeywords = ['earned', 'earned leave'];
    final religiousKeywords = ['religious', 'religious leave'];

    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final adminProvider = Provider.of<AdminManagementProvider>(context, listen: false);
    final navProvider = Provider.of<AdminNavigationProvider>(context, listen: false);

    try {
      await Future.wait([
        deviceProvider.getAllDevicesFromApi(FaceLocalData.adminMacId).catchError((e, stackTrace) {
          print('Error adding device: $e\n$stackTrace');
        }),
        employeeProvider.loadProfiles(fromAdminNavigation: true, macId: FaceLocalData.adminMacId).catchError((e, stackTrace) {
          print('Error loading employee profiles: $e\n$stackTrace');
        }),
        timeProvider.initialize().catchError((e, stackTrace) {
          print('Error initializing time provider: $e\n$stackTrace');
        }),
        taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId).catchError((e) {
          print('Task fetch error: $e');
        }),
        adminProvider.LoadAdmins(FaceLocalData.adminMacId).catchError((e) {
          print('Admin load error: $e');
        }),
      ]);

      // Optional: Wait briefly for smoother UX
      // await Future.delayed(Duration(milliseconds: 300));
    } catch (e, stackTrace) {
      print('Unexpected error during parallel loading: $e\n$stackTrace');
    }

    final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    final homeProvider = Provider.of<HomePageProvider>(context, listen: false);

    int lateCount = 0;
// === Step 1: Parallel fetch attendance & leave ===
    await Future.wait([
      (() async {
        try {
          dailyAttendanceProvider.updateSelectedDate(timeProvider.currentDateTime);
          await Future.delayed(Duration(microseconds: 10));
          await dailyAttendanceProvider.fetchAttendanceByDateAndDevice(
            context,
            macId: FaceLocalData.adminMacId,
            date: formatDateToYMD(dailyAttendanceProvider.selectedDate!),
          );

          for (final employee in employeeProvider.profiles) {
            if (await dailyAttendanceProvider.checkLateOnNot(employee, context)) {
              lateCount++;
            }
          }
        } catch (e, stack) {
          print('Error fetching daily attendance: $e\n$stack');
        }
      })(),
      (() async {
        try {
          await leaveProvider.getAllApplication(FaceLocalData.adminMacId);
          List<LeaveApplication> tempAll =
              _getFilteredApplications(leaveProvider.allEmployeeApllication, dailyAttendanceProvider);
          for (var leave in tempAll) {
            final category = leave.leaveCategory.toLowerCase().trim();
            if (sickKeywords.contains(category))
              sickLeave++;
            else if (casualKeywords.contains(category))
              casualLeave++;
            else if (annualKeywords.contains(category))
              annualLeave++;
            else if (maternityKeywords.contains(category))
              maternityLeave++;
            else if (paternityKeywords.contains(category))
              paternityLeave++;
            else if (bereavementKeywords.contains(category))
              bereavementLeave++;
            else if (marriageKeywords.contains(category))
              marriageLeave++;
            else if (compensatoryKeywords.contains(category))
              compensatoryLeave++;
            else if (unpaidKeywords.contains(category))
              unpaidLeave++;
            else if (studyKeywords.contains(category))
              studyLeave++;
            else if (emergencyKeywords.contains(category))
              emergencyLeave++;
            else if (publicHolidayKeywords.contains(category))
              publicHoliday++;
            else if (adoptionKeywords.contains(category))
              adoptionLeave++;
            else if (parentalKeywords.contains(category))
              parentalLeave++;
            else if (religiousKeywords.contains(category))
              religiousLeave++;
            else if (earnKeywords.contains(category))
              earnedLeave++;
            else
              otherLeave++;
          }
        } catch (e) {
          print('Error fetching leave applications: $e');
        }
      })(),
    ]);
    int totalValidEmployee = employeeProvider.profiles.where((e) => isValidEmployee(e)).toList().length;

// === Step 2: Set values to home provider (sequential) ===
    try {
      homeProvider.updateSelectedDate(timeProvider.currentDateTime);
      homeProvider.setTotalEmployee(totalValidEmployee);
      homeProvider.setPresentEmployee(dailyAttendanceProvider.presentList.length);
      homeProvider.setAbsentEmployee(dailyAttendanceProvider.absentList.length);
      homeProvider.setLatePunch(lateCount);

      homeProvider.setSickLeave(sickLeave);
      homeProvider.setCasualLeave(casualLeave);
      homeProvider.setAnnualLeave(annualLeave);
      homeProvider.setOtherLeave(otherLeave);
      homeProvider.setEarnedLeave(earnedLeave);
      homeProvider.setMaternityLeave(maternityLeave);
      homeProvider.setPaternityLeave(paternityLeave);
      homeProvider.setBereavementLeave(bereavementLeave);
      homeProvider.setMarriageLeave(marriageLeave);
      homeProvider.setCompensatoryLeave(compensatoryLeave);
      homeProvider.setUnpaidLeave(unpaidLeave);
      homeProvider.setStudyLeave(studyLeave);
      homeProvider.setEmergencyLeave(emergencyLeave);
      homeProvider.setPublicHoliday(publicHoliday);
      homeProvider.setAdoptionLeave(adoptionLeave);
      homeProvider.setParentalLeave(parentalLeave);
      homeProvider.setReligiousLeave(religiousLeave);
    } catch (e) {
      print('HomeProvider Initialize Problem: $e');
    }

    navProvider.setIndex(0);
    Navigator.pop(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ShowCaseWidget(
                  builder: (context) => AdminNavigationPage(fromEmployee: null, previous: null),
                )),
      );
    });
  }

  Future<void> JustpushToAdminNavigationPage(BuildContext context) async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ShowCaseWidget(
                  builder: (context) => AdminNavigationPage(),
                )),
      );
    });
  }

  // Future<void> takeAllPermissions() async {
  //   await Permission.bluetoothScan.request();
  //   await Permission.bluetoothConnect.request();
  //   await Permission.location.request();
  //   await Permission.storage.request();
  //   if (Platform.isIOS) await Permission.photos.request();
  //   if (Platform.isAndroid) await Permission.manageExternalStorage.request();
  // }
  Future<void> takeAllPermissions() async {
    await Permission.bluetoothScan.request();

    await Permission.bluetoothConnect.request();

    await Permission.location.request();

    // await Permission.storage.request();

    if (Platform.isIOS) await Permission.photos.request();

    // if (Platform.isAndroid) await Permission.manageExternalStorage.request();
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void showIpInputDialog(BuildContext context, Function(String ipAddress) onSave) {
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Server IP'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: ipController,
            decoration: InputDecoration(
              hintText: FaceLocalData.apiBase.isNotEmpty
                  ? FaceLocalData.apiBase.substring(7, FaceLocalData.apiBase.length)
                  : '192.168.1.126:8181',
              labelText: 'IP Address',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.url,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter IP address';
              }
              final ipRegex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}:\d{1,5}$');
              if (!ipRegex.hasMatch(value)) {
                return 'Invalid IP format';
              }

              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                onSave(ipController.text.trim());
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<bool?> checkEmailExists(String email) async {
    print('checkEmailExists');
    final adminApiService = AdminLoginService();
    bool? have = await adminApiService.checkEmailExists(email);
    print('have : $have');
    return have;
  }

  Future<void> SaveLocalData(String email) async {
    print('SaveLocalData');
    final adminApiService = AdminLoginService();
    List<String> macIds = await adminApiService.getAllMacIdForGmail(email);
    adminApiService.GetAdminDataAndSet(email);
    if (macIds.isEmpty) {
      throw Exception("No device for this Admin");
    }

    FaceLocalData.adminMacId = macIds[0];
    FaceLocalData.adminName = LocalData.userName;
    FaceLocalData.adminRemember = true;
    FaceLocalData.saveAdminData();
    print('FaceLocalData.adminMacId: ${FaceLocalData.adminMacId}');
  }

  void confirmationDialog(BuildContext context) {
    // final employeeProvider = Provider.of<EmployeeProvider>(
    //   context,
    //   listen: false,
    // );

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with question mark
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade50,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.sure,
                      height: 50.sp,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title text
                Text(
                  '${AppLocalizations.of(context)!.areYouSure}?',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  'Do you want to clear face recognition?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
                    color: DColors.black.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: DColors.primary.withOpacity(0.1),
                          foregroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text('Cancel'),
                      ),
                    ),
                    // Delete button
                    const SizedBox(width: 16),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // await resetFullData();
                          Navigator.of(context).pop();
                          DSnackBar.successSnackBar(title: "Message Data Clear Successfully");
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(width: 1, color: DColors.warning),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: DColors.primary),
                          ),
                        ),
                        child: Text('Clear'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<LeaveApplication> _getFilteredApplications(
      List<LeaveApplication> applications, DailyAttendanceProvider dailyAttendanceProvider) {
    return applications.where((app) {
      // Filter by leave type

      // Filter by date if selected
      bool matchesDate = dailyAttendanceProvider.selectedDate == null ||
          _isDateInRange(dailyAttendanceProvider.selectedDate!, app.startDate, app.endDate);
      // print('matchesDate : $matchesDate');

      return matchesDate;
    }).toList();
  }

  bool _isDateInRange(DateTime date, String startStr, String endStr) {
    try {
      if (startStr.isEmpty) return false;
      // print('Is Date in Range check: $date start: $startStr end: $endStr');

      DateTime start = DateTime.parse(startStr);
      DateTime end = endStr.isEmpty ? start : DateTime.parse(endStr);

      // Convert all to "date only" (no time part)
      DateTime checkDate = DateTime(date.year, date.month, date.day);
      DateTime startDate = DateTime(start.year, start.month, start.day);
      DateTime endDate = DateTime(end.year, end.month, end.day);

      // print('Is Date in Range check: $checkDate start: $startDate end: $endDate');

      // Return true if within inclusive range
      return (checkDate.isAtSameMomentAs(startDate) || checkDate.isAfter(startDate)) &&
          (checkDate.isAtSameMomentAs(endDate) || checkDate.isBefore(endDate));
    } catch (e) {
      print('Error in _isDateInRange: $e');
      return false;
    }
  }
}
