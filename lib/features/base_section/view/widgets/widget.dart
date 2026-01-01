import 'package:com.grozziie.printer/features/base_section/view/widgets/wifi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../common_function/function/connect_device_All2.dart';
import '../../../../common_function/function/connect_device_all.dart';
import '../../../../common_function/style/button/card_option_button.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../data_layer/server/model/document_print/dot_model_class.dart';
import '../../../../data_layer/server/model/label_print/printer_model.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/default_sizes/sizes.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../provider/base_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Widget buildBottomSheetOptions({
  required BuildContext context,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
}) {
  return Row(
    children: [
      CardOptionButton(
        imagePath: 'assets/home/document.png',
        title: AppLocalizations.of(context)!.documentPrint,
        onTap: () {
          Navigator.pop(context);
          PrimaryBottomSheet.pickerBottomSheet(
            context: context,
            onPressed: (bool allowMultiple) async {
              if (allowMultiple) {
                baseProvider.selectMultipleDocument(context, type);
              } else {
                await baseProvider.pickFile(context, allowMultiple, type);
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
          Navigator.pushNamed(context, dashboardRoute);
        },
      ),
    ],
  );
}

Widget buildBottomSheetOptionsForBTorWIFI({
  required BuildContext context,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
  bool zapModel = false,
}) {
  return Column(
    children: [
      zapModel
          ? Container(
        margin: REdgeInsets.all(5),
        padding: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: ListTile(
          leading: Image.asset(
            'assets/home/bt.png',
            width: 24.0,
            height: 24.0,
            color: DColors.primary,
          ),
          title: Text(AppLocalizations.of(context)!.connectBluetooth,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          dense: true,
          trailing: GestureDetector(
            onTap: () async {
              await LocalData.saveLocalData<String>("isCheckWifiBluetoothSection", "Bluetooth");
              var btName = await LocalData.getLocalData('dotDeviceName');
              await BluetoothConstants.connectedDevice?.disconnect();
              Navigator.pop(context);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                isDismissible: false,
                widget: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(btName.toString()),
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
                    SizedBox(
                      height: DSizes.spaceBtwItems.h,
                    ),
                    Row(
                      children: [
                        CardOptionButton(
                          imagePath: 'assets/home/document.png',
                          title: AppLocalizations.of(context)!.documentPrint,
                          onTap: () async {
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
                          onTap: () async {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, RouteNames.dotLabelDashboardScreen);
                          },
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
            child: Container(
              height: MediaQuery.of(context).size.height / 20,
              width: MediaQuery.of(context).size.width / 4.5,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.connect,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
        ),
      )
          : SizedBox.shrink(),
      SizedBox(width: DSizes.spaceBtwItems.w),
      Container(
        margin: REdgeInsets.all(5),
        padding: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: ListTile(
          leading: Image.asset(
            'assets/home/wifi.png',
            width: 24.0,
            height: 24.0,
            color: DColors.primary,
          ),
          title: Text(
            AppLocalizations.of(context)!.connectWiFi,
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          dense: true,
          trailing: GestureDetector(
            onTap: () async {
              await LocalData.saveLocalData<String>("isCheckWifiBluetoothSection", "Wifi");
              Navigator.pop(context);
              showWifiSettingsBottomSheet(context, 'dotDevice');
            },
            child: Container(
              height: MediaQuery.of(context).size.height / 20,
              width: MediaQuery.of(context).size.width / 4.5,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.connect,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildScanManualOptions({
  required BuildContext context,
  required String deviceKey,
  required String printerTitle,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
}) {
  return Row(
    children: [
      CardOptionButton(
        imagePath: 'assets/home/scan.png',
        title: AppLocalizations.of(context)!.scan,
        onTap: () async {
          Navigator.pop(context);
          final result = await Navigator.push(
              context, MaterialPageRoute(builder: (_) => ConnectDevice2All(deviceName: deviceKey)));
          print("result: $result");

          if (result == true) {
            if (type.contains('THERMAL')) {
              final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');

              bool isZap = await isZipModelForThermal(bluetoothName!);
              print(isZap);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(
                  AppLocalizations.of(context)!.connectDevice,
                  style: TextStyle(fontSize: 14),
                ),
                widget: buildBottomSheetOptionsForBTorWIFIForThermal(
                    context: context,
                    type: type,
                    dashboardRoute: dashboardRoute,
                    baseProvider: baseProvider,
                    zapModel: isZap),
              );
              /*await BluetoothConstants.connectedDevice?.disconnect();
              PrimaryBottomSheet.showBottomSheet(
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
              );*/
            }

            if (type.contains('DOT')) {
              final bluetoothName = await LocalData.getLocalData<String>('dotDeviceName');
              bool isZap = await isZipModel(bluetoothName!);
              print(isZap);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(
                  AppLocalizations.of(context)!.connectDevice,
                  style: TextStyle(fontSize: 14),
                ),
                widget: buildBottomSheetOptionsForBTorWIFI(
                    context: context,
                    type: type,
                    dashboardRoute: dashboardRoute,
                    baseProvider: baseProvider,
                    zapModel: isZap),
              );
            }
          }
        },
      ),
      SizedBox(width: DSizes.spaceBtwItems.w),
      CardOptionButton(
        height: 100.h,
        imagePath: 'assets/home/input.png',
        title: AppLocalizations.of(context)!.connectManually,
        onTap: () async {
          Navigator.pop(context);
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConnectDeviceAll(deviceName: deviceKey),
            ),
          );
          print("result: $result");
          if (result == true) {
            if (type.contains('THERMAL')) {
              final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');
              bool isZap = await isZipModelForThermal(bluetoothName!);
              print(isZap);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(
                  AppLocalizations.of(context)!.connectDevice,
                  style: TextStyle(fontSize: 14),
                ),
                widget: buildBottomSheetOptionsForBTorWIFIForThermal(
                    context: context,
                    type: type,
                    dashboardRoute: dashboardRoute,
                    baseProvider: baseProvider,
                    zapModel: isZap),
              );
            }

            if (type.contains('DOT')) {
              final bluetoothName = await LocalData.getLocalData<String>('dotDeviceName');
              bool isZap = await isZipModel(bluetoothName!);
              print(isZap);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                bottomTitle: Text(
                  AppLocalizations.of(context)!.connectDevice,
                  style: TextStyle(fontSize: 14),
                ),
                widget: buildBottomSheetOptionsForBTorWIFI(
                    context: context,
                    type: type,
                    dashboardRoute: dashboardRoute,
                    baseProvider: baseProvider,
                    zapModel: isZap),
              );
            }
          }
        },
      ),
    ],
  );
}

Widget buildAddAnotherDeviceButton({
  required BuildContext context,
  required String printerTitle,
  required String deviceKey,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
}) {
  return SizedBox(
    width: 180.w,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        backgroundColor: Colors.blue.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: () async {
        Navigator.of(context).pop();
        PrimaryBottomSheet.showBottomSheet(
          context: context,
          isDismissible: false,
          bottomTitle: Text(
            printerTitle,
            style: TextStyle(fontSize: 14),
          ),
          widget: buildScanManualOptions(
            context: context,
            deviceKey: deviceKey,
            printerTitle: printerTitle,
            type: type,
            dashboardRoute: dashboardRoute,
            baseProvider: baseProvider,
          ),
        );
      },
      icon: Icon(Icons.print, color: DColors.primary),
      label: Text(
        AppLocalizations.of(context)!.addAnotherDevice,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: DColors.primary, fontSize: 14),
      ),
    ),
  );
}

Future<bool> isZipModel(String modelNo) async {
  List<DotPrintModelClass> models = await DotPrintModelClass.loadFromLocal();

  final normalizedInput = modelNo.trim().toLowerCase();

  return models.any((model) {
    final normalizedModelNo = model.modelNo?.trim().toLowerCase() ?? '';
    final normalizedType = model.type?.trim().toLowerCase() ?? '';

    return normalizedInput.startsWith(normalizedModelNo) && normalizedType == "zip";
  });
}

Future<bool> isZipModelForThermal(String modelNo) async {
  List<PrintModelClass> models = await PrintModelClass.loadFromLocal();

  final normalizedInput = modelNo.trim().toLowerCase();

  return models.any((model) {
    final normalizedModelNo = model.modelNo?.trim().toLowerCase() ?? '';
    final normalizedType = model.command?.trim().toLowerCase() ?? '';

    return normalizedInput.startsWith(normalizedModelNo) && normalizedType == "zip";
  });
}

Widget buildBottomSheetOptionsForBTorWIFIForThermal({
  required BuildContext context,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
  bool zapModel = false,
}) {
  return Column(
    children: [
      zapModel
          ? Container(
        margin: REdgeInsets.all(5),
        padding: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: ListTile(
          leading: Image.asset(
            'assets/home/wifi.png',
            width: 24.0,
            height: 24.0,
            color: DColors.primary,
          ),
          title: Text(
            AppLocalizations.of(context)!.connectWiFi,
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          dense: true,
          trailing: GestureDetector(
            onTap: () async {
              await LocalData.saveLocalData<String>("isCheckWifiBluetoothSectionForThermal", "Wifi");
              Navigator.pop(context);
              showWifiSettingsBottomSheet(context, 'thermalDevice');
            },
            child: Container(
              height: MediaQuery.of(context).size.height / 20,
              width: MediaQuery.of(context).size.width / 4.5,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.connect,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
        ),
      )
          : SizedBox.shrink(),
      SizedBox(width: DSizes.spaceBtwItems.w),
      Container(
        margin: REdgeInsets.all(5),
        padding: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: ListTile(
          leading: Image.asset(
            'assets/home/bt.png',
            width: 24.0,
            height: 24.0,
            color: DColors.primary,
          ),
          title: Text(AppLocalizations.of(context)!.connectBluetooth,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          dense: true,
          trailing: GestureDetector(
            onTap: () async {
              await LocalData.saveLocalData<String>("isCheckWifiBluetoothSectionForThermal", "Bluetooth");
              var btName = await LocalData.getLocalData('thermalDeviceName');
              await BluetoothConstants.connectedDevice?.disconnect();
              Navigator.pop(context);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                isDismissible: false,
                widget: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(btName.toString()),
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
                    SizedBox(
                      height: DSizes.spaceBtwItems.h,
                    ),
                    Row(
                      children: [
                        CardOptionButton(
                          imagePath: 'assets/home/document.png',
                          title: AppLocalizations.of(context)!.documentPrint,
                          onTap: () async {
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
                          onTap: () async {
                            Navigator.pop(context);
                            Navigator.pushNamed(context, RouteNames.thermalLabelDashboardScreen);
                          },
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
            child: Container(
              height: MediaQuery.of(context).size.height / 20,
              width: MediaQuery.of(context).size.width / 4.5,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.connect,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
        ),
      )
    ],
  );
}