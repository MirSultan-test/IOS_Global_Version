import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../attendance_machine/utils/blu_constant.dart';
import '../../data_layer/local/model/local_main_widget_container_model.dart';
import '../../data_layer/server/model/label_print/widget_model/server_main_container_table.dart';
import '../../route/route_name.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../authentication/signing/provider/signing_provider.dart';
import '../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../label_print/created_label/view/created_label.dart';

class AllModel extends StatefulWidget {
  static const routeName = '/attDeviceInfo';
  const AllModel({super.key});

  @override
  State<AllModel> createState() => _AllModelState();
}

class _AllModelState extends State<AllModel> {
  bool _isLocalLoading = true;
  bool _isServerLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await context.labelDashboardModelProvider.fetchLoadData();
      setState(() {
        _isLocalLoading = false;
      });

      await context.serverLabelModelProvider.fetchData(printerType: 'SDot');
      setState(() {
        _isServerLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (BluetoothConstants.connectedDevice != null) {
            BluetoothConstants.connectedDevice!.disconnect();
            BluetoothConstants.connectedDevice = null;
          }

          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
      },
      child: DefaultTabController(
        initialIndex: 0,
        length: 2, // Number of tabs
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: DColors.primary),
                onPressed: () {
                  if (BluetoothConstants.connectedDevice != null) {
                    BluetoothConstants.connectedDevice!.disconnect();
                    BluetoothConstants.connectedDevice = null;
                  }
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
                  );
                },
              ),
            ),
            leadingWidth: 30,
            title: Center(
                child: Text(AppLocalizations.of(context)!.models,
                    style: Theme.of(context).textTheme.titleMedium)),
            bottom: TabBar(
              unselectedLabelColor: DColors.primary.withOpacity(0.5),
              labelColor: DColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black,
                    width: 2.0,
                  ),
                ),
              ),
              tabs: [
                Tab(
                  text: AppLocalizations.of(context)!.createModels,
                ),
                Tab(
                  text: AppLocalizations.of(context)!.onlineModels,
                ),
              ],
            ),
          ),
          body: DecoratedBox(
            decoration: BoxDecoration(color: Colors.grey.shade200),
            child: TabBarView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(DSizes.paddingMd),
                  child: _isLocalLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: DSizes.spaceBtwItems),
                            context.labelDashboardModelProvider.sDotFilteredDataList.isNotEmpty
                                ? _buildRecentUsage(context.labelDashboardModelProvider.sDotFilteredDataList)
                                : Center(child: Text(AppLocalizations.of(context)!.createAModel)),

                            //const Spacer(),
                          ],
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(DSizes.paddingMd),
                  child: _isServerLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: DSizes.spaceBtwItems),
                            context.serverLabelModelProvider.sDotFilteredDataList.isNotEmpty
                                ? _buildRecentUsageOnline(
                                    context.serverLabelModelProvider.sDotFilteredDataList)
                                : Center(child: Text(AppLocalizations.of(context)!.createAModel)),

                            //const Spacer(),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentUsage(List<MainContainerModelClass> containers) {
    return Expanded(
      child: ListView.builder(
        itemCount: containers.length,
        itemBuilder: (context, index) {
          final container = containers[index];
          //final isSelected = container.id == selectedContainerId;

          return InkWell(
            onTap: () async {
              await showEditDeleteBottomSheetDialog(container.id, container.containerWidth,
                  container.containerHeight, "Local", container.responsiveHeight, container.responsiveWidth);
            },
            child: Card(
              color: Colors.white,
              margin: REdgeInsets.symmetric(vertical: 5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide.none,
              ),
              child: Padding(
                padding: REdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: REdgeInsets.symmetric(vertical: 5),
                        child: SizedBox(
                          height: 100.h,
                          child: container.containerImageBitmapData != null
                              ? Image.memory(
                                  container.containerImageBitmapData!,
                                  height: 100.h,
                                )
                              : const Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${AppLocalizations.of(context)!.name}: ${container.containerName}'),
                          SizedBox(height: 10.h),
                          Text(
                              '${AppLocalizations.of(context)!.size}: ${container.containerWidth} * ${container.containerHeight}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentUsageOnline(List<ServerMainContainerTableModel> containers) {
    return Expanded(
      child: ListView.builder(
        itemCount: containers.length,
        itemBuilder: (context, index) {
          final container = containers[index];
          //final isSelected = container.id == selectedContainerId;

          return InkWell(
            onTap: () async {
              await showEditDeleteBottomSheetDialogServer(
                  container.id,
                  container.containerWidth,
                  container.containerHeight,
                  "Server",
                  container.responsiveHeight!,
                  container.responsiveWidth!);
            },
            child: Card(
              color: Colors.white,
              margin: REdgeInsets.symmetric(vertical: 5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide.none,
              ),
              child: Padding(
                padding: REdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: REdgeInsets.symmetric(vertical: 5),
                        child: SizedBox(
                          height: 100.h,
                          child: container.containerImageBitmapData != null
                              ? Image.memory(
                                  container.containerImageBitmapData!,
                                  height: 100.h,
                                )
                              : const Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${AppLocalizations.of(context)!.name}: ${container.containerName}'),
                          SizedBox(height: 10.h),
                          Text(
                              '${AppLocalizations.of(context)!.size}: ${container.containerWidth} * ${container.containerHeight}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> showEditDeleteBottomSheetDialog(var containerId, var containerWidth, var containerHeight,
      String platform, double responsiveHeight, double responsiveWeight) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: REdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Divider(color: Colors.grey, height: 4),
              ListTile(
                contentPadding: REdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                leading: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                title:
                    Text(AppLocalizations.of(context)!.edit, style: Theme.of(context).textTheme.titleSmall),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreatedLabel(
                          selectPrinter: "SDot",
                          selectPlatform: platform,
                          mainContainerId: containerId!,
                          paperWidth: containerWidth,
                          paperHeight: containerHeight,
                          responsiveHeight: responsiveHeight,
                          responsiveWidth: responsiveWeight,
                        ),
                      ));
                },
              ),
              const Divider(color: Colors.grey, height: 4),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  AppLocalizations.of(context)!.delete,
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  bool confirmDelete = await CustomAlertDialog().showDeleteWarningDialog(context);
                  if (confirmDelete) {
                    context.serverLabelModelProvider
                        .deleteServerWidgetItem(mainContainerId: containerId!, printerType: 'SDot');

                    setState(() {
                      context.serverLabelModelProvider.sDotFilteredDataList.removeWhere(
                        (element) => element.id == containerId,
                      );
                    });

                    /* _isServerLoading = false;
                    setState(() {});*/

                    Navigator.pop(context);
                  }
                },
              ),
              const Divider(color: Colors.grey, height: 4),
            ],
          ),
        );
      },
    );
  }

  Future<void> showEditDeleteBottomSheetDialogServer(var containerId, var containerWidth, var containerHeight,
      String platform, double responsiveHeight, double responsiveWeight) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: REdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Divider(color: Colors.grey, height: 4),
              ListTile(
                contentPadding: REdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                leading: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                title:
                    Text(AppLocalizations.of(context)!.edit, style: Theme.of(context).textTheme.titleSmall),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreatedLabel(
                          selectPrinter: "SDot",
                          selectPlatform: platform,
                          mainContainerId: containerId!,
                          paperWidth: containerWidth,
                          paperHeight: containerHeight,
                          responsiveHeight: responsiveHeight,
                          responsiveWidth: responsiveWeight,
                        ),
                      ));
                },
              ),
              const Divider(color: Colors.grey, height: 4),
              isAdmin
                  ? ListTile(
                      leading: const Icon(Icons.delete, color: Colors.red),
                      title: Text(
                        AppLocalizations.of(context)!.delete,
                        style: const TextStyle(color: Colors.red),
                      ),
                      onTap: () async {
                        bool confirmDelete = await CustomAlertDialog().showDeleteWarningDialog(context);
                        if (confirmDelete) {
                          context.serverLabelModelProvider
                              .deleteServerWidgetItem(mainContainerId: containerId!, printerType: 'SDot');

                          setState(() {
                            context.serverLabelModelProvider.sDotFilteredDataList.removeWhere(
                              (element) => element.id == containerId,
                            );
                          });

                          /* _isServerLoading = false;
                    setState(() {});*/

                          Navigator.pop(context);
                        }
                      },
                    )
                  : Container(),
              const Divider(color: Colors.grey, height: 4),
            ],
          ),
        );
      },
    );
  }
}
