import 'package:com.grozziie.printer/features/base_section/view/widgets/search_ip.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/widget.dart';
import 'package:com.grozziie.printer/features/power_bank/connect_device_2_power.dart';
import 'package:com.grozziie.printer/features/power_bank/power_main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../attendance_machine/att_bt_main.dart';
import '../../../../attendance_machine/att_main.dart';
import '../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../common_function/function/bluetooth_handler.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import '../../../../utility/bluetooth_permission/bluetooth_permission.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/local_storage/local_data.dart';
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

class MenuOption extends StatefulWidget {
  const MenuOption({super.key});

  @override
  State<MenuOption> createState() => _MenuOptionState();
}

class _MenuOptionState extends State<MenuOption> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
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
              child: Column(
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
                        svgPaths: const [
                          'assets/icons/thermal_1.svg',
                          'assets/icons/thermal_2.svg',
                        ],
                        title: AppLocalizations.of(context)!.thermalPrinter,
                        onTap: () {
                          BluetoothHandler.checkBluetoothPermission(
                            onBluetoothOn: () async {
                              final baseProvider = Provider.of<BaseProvider>(context, listen: false);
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
                              final baseProvider = Provider.of<BaseProvider>(context, listen: false);
                              final hasDevice = await LocalData.getLocalData<String>('dotDevice') != null;
                              final checkConnectivity = await LocalData.getLocalData<String>('isCheckWifiBluetoothSection');

                              final bluetoothName = await LocalData.getLocalData<String>('dotDeviceName');

                              await BluetoothConstants.connectedDevice?.disconnect();

                              if (hasDevice) {
                                if (checkConnectivity == "Wifi") {
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => SearchIp()));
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

                  /// second Option Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      /// attendance section
                      CardOptionButton(
                        imagePath: 'assets/home/attendance.png',
                        title: AppLocalizations.of(context)!.attendanceMachine,
                        onTap: () {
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

                      /// PowerBank section
                      CardOptionButton(
                        imagePath: 'assets/home/powerBank.png',
                        title: AppLocalizations.of(context)!.powerBank,
                        onTap: () async {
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
                    ],
                  ),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
