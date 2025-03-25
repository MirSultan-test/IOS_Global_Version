import 'dart:async';
import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_level_main.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_model_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:com.grozziie.printer/created_label_widgets/save_function/local_database/insert_local_data_class.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../default/function_button.dart';
import '../../../shop/provider/product_provider.dart';
import '../../../ui/widget/option_container.dart';
import '../../../utility/app_style.dart';
import '../../save_function/local_database/template_database_helper.dart';
import '../../save_function/model_class/local_main_widget_container_model.dart';
import 'dot_page_size.dart';

class DotDashboardScreen extends StatefulWidget {
  const DotDashboardScreen({super.key});

  @override
  State<DotDashboardScreen> createState() => DotDashboardScreenState();
}

class DotDashboardScreenState extends State<DotDashboardScreen> {
  List<MainContainerModelClass> containers = [];

  loadData() async {
    try {
      List<MainContainerModelClass> data = await LocalDataBaseSave.retrieveAllMainContainers();
      if (data.isNotEmpty) {
        var filteredData = data.where((item) => item.printerType == 'Dot').toList();
        setState(() {
          containers = filteredData;
        });
      }
    } catch (e) {
      debugPrint('Error retrieving containers: $e');
    }
  }

  @override
  void initState() {
    loadData();
    super.initState();
  }

  @override
  void dispose() {
    TemplateDatabaseHelper.closeDatabase();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await Navigator.pushNamed(context, BottomNavBar.routeName);
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: appBar3('Dot ${AppLocalizations.of(context)!.labelPrint}', context),
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.all(8.0),
            child: Column(
              children: [
                PresentationSliderDot(
                  imageUrls: context.read<ProductProvider>().labelPageSliderImage,
                  sliderImageProductLinks: context.read<ProductProvider>().labelPageSliderLinkImage,
                ),
                _buildContainerPrint(),
                Container(
                  margin: REdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.of(context)!.recentUsage,
                    style: bodyMedium.copyWith(fontSize: 18.sp, fontFamily: pMedium),
                  ),
                ),
                _buildRecentUsage(containers),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentUsage(List<MainContainerModelClass> containers) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      height: 300.h,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0xff1AADFF).withOpacity(0.05),
            spreadRadius: 2,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListView.builder(
        itemCount: containers.length,
        itemBuilder: (context, index) {
          final containerId = containers[index].id;
          final containerWidth = containers[index].containerWidth;
          final containerHeight = containers[index].containerHeight;
          return InkWell(
            onTap: () async {
              await showEditDeleteBottomSheetDialog(
                  containerId, containerWidth.toDouble(), containerHeight.toDouble(), 'Local');
            },
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: Padding(
                padding: REdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: REdgeInsets.symmetric(vertical: 5),
                        child: SizedBox(
                          height: 100,
                          child: containers[index].containerImageBitmapData != null
                              ? Image.memory(
                                  containers[index].containerImageBitmapData!,
                                  height: 100,
                                )
                              : const Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${AppLocalizations.of(context)!.name}: ${containers[index].containerName}'),
                          SizedBox(height: 10.h),
                          Text(
                              '${AppLocalizations.of(context)!.size}: ${containers[index].containerWidth} * ${containers[index].containerHeight}'),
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

  Container _buildContainerPrint() {
    return Container(
      margin: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [


          OptionContainer(
            image: const AssetImage('assets/home/model.png'),
            labelText: AppLocalizations.of(context)!.model,
            onTap: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DotModelScreen(),
                  ));
            },
          ),
          OptionContainer(
            image: const AssetImage('assets/home/created_label.png'),
            labelText: AppLocalizations.of(context)!.createLabel,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const DotPrintPageDesign()));
            },
          ),


        ],
      ),
    );
  }

  Future<void> showEditDeleteBottomSheetDialog(
      var containerId, var containerWidth, var containerHeight, String checkDatabase) async {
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
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: Text(AppLocalizations.of(context)!.edit, style: const TextStyle(color: Colors.blue)),
                onTap: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DotLevelPrinter(
                          selectPlatform: checkDatabase,
                          mainContainerId: containerId,
                          getContainerWidth: containerWidth,
                          getContainerHeight: containerHeight,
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
                  Navigator.pop(context);

                  await LocalDataBaseSave.deleteMainContainer(containerId);

                  // Remove the container from the local list
                  containers.removeWhere((container) => container.id == containerId);
                  setState(() {});
                },
              ),
              const Divider(color: Colors.grey, height: 4),
            ],
          ),
        );
      },
    );
  }
}
