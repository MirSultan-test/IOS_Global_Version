import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/card_option_button.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'database/insert_local_data_class.dart';
import 'default_table_model.dart';
import 'model/local_main_widget_container_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SelectModel extends StatefulWidget {
  static const String routeName = '/selectModel';
  const SelectModel({super.key});

  @override
  State<SelectModel> createState() => _SelectModelState();
}

class _SelectModelState extends State<SelectModel> {
  List<MainContainerModelClass2> containers = [];
  int? selectedContainerId;

  @override
  void initState() {
    super.initState();
    loadData();
    _loadSelectedContainerId();
  }

  // Load containers from the database
  void loadData() async {
    try {
      List<MainContainerModelClass2> data =
          await LocalDataBaseSave2.retrieveAllMainContainers();
      if (data.isNotEmpty) {
        containers = data;
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error retrieving containers: $e');
    }
  }

  // Save the selected container ID to SharedPreferences
  Future<void> _saveSelectedContainerId(int containerId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedContainerId', containerId);
  }

  // Load the selected container ID from SharedPreferences
  Future<void> _loadSelectedContainerId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? savedId = prefs.getInt('selectedContainerId');

    if (savedId != null) {
      setState(() {
        selectedContainerId = savedId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          DAppBar.appBar(context, AppLocalizations.of(context)!.selectModel),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.modelList,
                style: Theme.of(context).textTheme.titleSmall),
            SizedBox(height: DSizes.spaceBtwItems),
            containers.isNotEmpty
                ? _buildRecentUsage(containers)
                : Center(
                    child: Text(AppLocalizations.of(context)!.createAModel)),

            //const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: PrimaryButton(
          height: DSizes.buttonHeight,
          onPressed: () {
            _showCreateModelOptionsDialog(context);
          },
          tittleText: Text(AppLocalizations.of(context)!.createModel),
        )


        // Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceAround,
        //   children: [
        //     Flexible(
        //         child: CancelButton(
        //       height: DSizes.buttonHeight,
        //       onPressed: () {
        //         _showCreateModelOptionsDialog(context);
        //       },
        //       tittle: AppLocalizations.of(context)!.createModel,
        //     )),
        //     SizedBox(width: DSizes.spaceBtwItems),
        //     Flexible(
        //         child: PrimaryButton(
        //             height: DSizes.buttonHeight,
        //             onPressed: () {
        //               DSnackBar.successSnackBar(
        //                   title: AppLocalizations.of(context)!.setSuccessfully);
        //               Navigator.of(context).pop();
        //             },
        //             tittleText: Text(AppLocalizations.of(context)!.saveModel))),
        //   ],
        // ),
      ),
    );
  }

  Widget _buildRecentUsage(List<MainContainerModelClass2> containers) {
    return Expanded(
      child: ListView.builder(
        itemCount: containers.length,
        itemBuilder: (context, index) {
          final container = containers[index];
          final isSelected = container.id == selectedContainerId;

          return InkWell(
            onLongPress: () async {
              await showEditDeleteBottomSheetDialog(container.id,
                  container.containerWidth, container.containerHeight);
            },
            onTap: () {
              setState(() {
                selectedContainerId = container.id; // Update selected item
                _saveSelectedContainerId(
                    container.id!); // Save to SharedPreferences
              });
            },
            child: Card(
              margin: REdgeInsets.symmetric(vertical: 5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: isSelected
                    ? BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2) // Highlight selected item
                    : BorderSide.none,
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
                          Text(
                              '${AppLocalizations.of(context)!.name}: ${container.containerName}'),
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

  Future<void> showEditDeleteBottomSheetDialog(
      var containerId, var containerWidth, var containerHeight) async {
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
                contentPadding:
                    REdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                leading:
                    Icon(Icons.edit, color: Theme.of(context).primaryColor),
                title: Text(AppLocalizations.of(context)!.edit,
                    style: Theme.of(context).textTheme.titleSmall),
                onTap: () {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DefaultTableModel(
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

                  await LocalDataBaseSave2.deleteMainContainer2(containerId);

                  // Remove the container from the local list
                  containers
                      .removeWhere((container) => container.id == containerId);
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

  void _showCreateModelOptionsDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                AppLocalizations.of(context)!.createModelType,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              content: SizedBox(
                height: MediaQuery.of(context).size.height * 0.22,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CardOptionButton(
                            imagePath: 'assets/home/input.png',
                            title: AppLocalizations.of(context)!.defaultValue,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const DefaultTableModel(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
