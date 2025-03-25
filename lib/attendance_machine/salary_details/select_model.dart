import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utility/app_style.dart';
import '../setting.dart';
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
      List<MainContainerModelClass2> data = await LocalDataBaseSave2.retrieveAllMainContainers();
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
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const Setting(),
              ),
            );
          },
        ),
        title: Text(
          AppLocalizations.of(context)!.selectModel,
          style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: REdgeInsets.symmetric(horizontal: 15, vertical: 10),
            alignment: Alignment.centerLeft,
            child: Text(
              AppLocalizations.of(context)!.modelList,
              style: bodyMedium.copyWith(fontSize: 18.sp, fontFamily: pMedium),
            ),
          ),
          containers.isNotEmpty
              ? _buildRecentUsage(containers)
              : Center(child: Text(AppLocalizations.of(context)!.createAModel)),
          //const Spacer(),
          const Spacer(),
          Padding(
            padding: REdgeInsets.symmetric(horizontal: 20.0),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  _showCreateModelOptionsDialog(context);
                },
                style: OutlinedButton.styleFrom(
                  padding: REdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xff004368)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.createModel,
                  style: TextStyle(fontSize: 18.sp, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
          SizedBox(height: 5.h),
          /*Padding(
            padding: REdgeInsets.symmetric(horizontal: 20.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  padding: REdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.saveModel,
                  style: TextStyle(fontSize: 18.sp, color: Colors.white),
                ),
              ),
            ),
          ),
          SizedBox(height: 5.h),*/
        ],
      ),
    );
  }

  Widget _buildRecentUsage(List<MainContainerModelClass2> containers) {
    return Container(
      margin: REdgeInsets.symmetric(horizontal: 15, vertical: 5),
      height: 400.h,
      child: ListView.builder(
        itemCount: containers.length,
        itemBuilder: (context, index) {
          final container = containers[index];
          final isSelected = container.id == selectedContainerId; // Check if selected

          return InkWell(
            onLongPress: () async {
              await showEditDeleteBottomSheetDialog(container.id, container.containerWidth, container.containerHeight);
            },
            onTap: () {
              setState(() {
                selectedContainerId = container.id; // Update selected item
                _saveSelectedContainerId(container.id!); // Save to SharedPreferences
              });
            },
            child: Card(
              margin: REdgeInsets.symmetric(vertical: 5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: isSelected
                    ? BorderSide(color: Theme.of(context).primaryColor, width: 2) // Highlight selected item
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

  Future<void> showEditDeleteBottomSheetDialog(var containerId, var containerWidth, var containerHeight) async {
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
                    Text(AppLocalizations.of(context)!.edit, style: TextStyle(color: Theme.of(context).primaryColor)),
                onTap: () {

                  Navigator.of(context).pop();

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
                style: TextStyle(color: Theme.of(context).primaryColor),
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
                          InkWell(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DefaultTableModel(), // Manual Scan
                              ),
                            ),
                            child: Container(
                              width: MediaQuery.of(context).size.height * 0.11,
                              height: MediaQuery.of(context).size.height * 0.11,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 2,
                                    blurRadius: 2,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Image.asset(
                                      'assets/home/input.png',
                                      fit: BoxFit.cover,
                                    ),
                                    Text(
                                      AppLocalizations.of(context)!.defaultValue,
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        overflow: TextOverflow.ellipsis,
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
