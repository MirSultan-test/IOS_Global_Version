import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_dashboard_screen.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/dot_printer/dot_level_main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/thermal_printer/dashboard_screen.dart';
import 'package:com.grozziie.printer/ui/signin_screen.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../save_function/model_class/server_main_container_model.dart';
import '../../save_function/server_function/server_api_integration.dart';

class DotModelScreen extends StatefulWidget {
  static const routeName = '/modelScreen';
  const DotModelScreen({super.key});

  @override
  State<DotModelScreen> createState() => ModelPageState();
}

class ModelPageState extends State<DotModelScreen> {
  int _selectedIndex = 0;

  TextEditingController searchController = TextEditingController();

  List<ServerContainerModel> dataList = [];
  List<ServerContainerModel> filteredDataList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    setState(() {
      _isLoading = true;
    });
    fetchData().then((_) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  Future<void> fetchData([dynamic subCategories]) async {
    try {
      final fetchedData = await ServerApiIntegration().getMainContainer(subCategories);
      if (fetchedData != null) {
        var filteredData = fetchedData.where((item) => item.printerType == 'Dot').toList();
        setState(() {
          dataList = filteredData;
          filteredDataList = List.from(dataList); // using for search item
        });
      } else {
        debugPrint("API request failed or returned null data");
      }
    } catch (e) {
      debugPrint("${AppLocalizations.of(context)!.failedToPick}: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> serverSaveCategoriesList = [
      AppLocalizations.of(context)!.general,
      AppLocalizations.of(context)!.retail,
      AppLocalizations.of(context)!.home,
      AppLocalizations.of(context)!.office,
      AppLocalizations.of(context)!.communication,
    ];


    List<String> server = [
      "general",
      "retail",
      "home",
      "office",
      "communication",
    ];

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const DotDashboardScreen()));
        return true;
      },
      child: Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
              ), // Change the icon as needed
              onPressed: () {
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => const DotDashboardScreen()));
              },
            ),
            title: Text(
              'Dot ${AppLocalizations.of(context)!.modelNumber}',
              style: TextStyle(color: Colors.black.withOpacity(0.6)),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Container
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  cursorColor: Theme.of(context).primaryColor,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).primaryColor,
                    ),
                    hintText: AppLocalizations.of(context)!.searchProduct,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() {
                      filteredDataList = dataList.where((item) {
                        if (item.containerName == null) {
                          return false;
                        }
                        return item.containerName!.toLowerCase().contains(value.toLowerCase());
                      }).toList();
                    });
                  },
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text(
                  AppLocalizations.of(context)!.recentUsage,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withOpacity(0.6),
                  ),
                ),
              ),

              Expanded(
                child: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (int index) async {
                        setState(() {
                          _isLoading = true;
                        });

                        _selectedIndex = index;
                        if (index == 0) {
                          dataList.clear();
                          filteredDataList.clear();
                          await fetchData();
                        } else if (index > 0 && index < serverSaveCategoriesList.length + 1) {
                          dataList.clear();
                          filteredDataList.clear();
                          String subCategory = server[index - 1];
                          await fetchData(subCategory);
                        }

                        setState(() {
                          _isLoading = false;
                        });
                      },
                      unselectedIconTheme: IconThemeData(color: Colors.grey.shade700),
                      unselectedLabelTextStyle: TextStyle(color: Colors.grey.shade500),
                      selectedIconTheme: const IconThemeData(color: primaryBlue),
                      selectedLabelTextStyle: const TextStyle(color: primaryBlue),
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        NavigationRailDestination(
                          icon: const Icon(Icons.border_all),
                          label: Text(AppLocalizations.of(context)!.allData),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.ac_unit),
                          label: Text(AppLocalizations.of(context)!.general),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.shopping_bag),
                          label: Text(AppLocalizations.of(context)!.retail),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.home_work),
                          label: Text(AppLocalizations.of(context)!.home),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.factory_outlined),
                          label: Text(AppLocalizations.of(context)!.office),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.connect_without_contact_rounded),
                          label: Text(
                            AppLocalizations.of(context)!.communication,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      flex: 2,
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : dataList.isEmpty
                              ? Center(child: Text(AppLocalizations.of(context)!.noDataAvailable))
                              : ListView.builder(
                                  itemCount: filteredDataList.length,
                                  itemBuilder: (context, index) {
                                    final containerId = filteredDataList[index].id;

                                    final containerWidth = filteredDataList[index].containerWidth?.toDouble();
                                    final containerHeight = filteredDataList[index].containerHeight?.toDouble();

                                    final imageDataBytes = filteredDataList[index].containerImageBitmapData;

                                    return InkWell(
                                      onTap: () async {
                                        debugPrint('containerId: $containerId');
                                        await showEditDeleteBottomSheetDialog(
                                            containerId, containerWidth, containerHeight, 'Server');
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
                                                    child: filteredDataList[index].containerImageBitmapData !=
                                                            null
                                                        ? Image.memory(imageDataBytes!)
                                                        : const Icon(Icons.image_not_supported, size: 50),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 15),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                        '${AppLocalizations.of(context)!.name}: ${filteredDataList[index].containerName}'),
                                                    SizedBox(height: 10.h),
                                                    Text(
                                                        '${AppLocalizations.of(context)!.size}: $containerWidth * $containerHeight'),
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
                    ),
                  ],
                ),
              ),
            ],
          )),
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
            children: [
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
              if (isAdmin)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text(
                    AppLocalizations.of(context)!.delete,
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    final bool isDeleted = await ServerApiIntegration().deleteMainContainerItem(containerId);
                    if (isDeleted) {
                      filteredDataList.removeWhere((item) => item.id == containerId);
                      Toaster.success('Deleted item Successfully');
                    } else {
                      Toaster.success('Deleted Failed');
                    }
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
