import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../attendance_machine/utils/blu_constant.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../data_layer/local/model/local_main_widget_container_model.dart';
import '../../utility/constants/colors.dart';
import '../../utility/default_sizes/sizes.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../label_print/created_label/view/created_label.dart';
import '../label_print/paper_size/view/widgets/common_row.dart';

class CreateModel extends StatefulWidget {
  const CreateModel({super.key});

  @override
  State<CreateModel> createState() => _CreateModelState();
}

class _CreateModelState extends State<CreateModel> {
  TextEditingController widthController = TextEditingController();
  TextEditingController heightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    setState(() {
      widthController.text = '72';
      heightController.text = '95';
    });
    context.labelDashboardModelProvider.fetchLoadData().then((_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    widthController.dispose();
    heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (BluetoothConstants.connectedDevice != null) {
          BluetoothConstants.connectedDevice!.disconnect();
          BluetoothConstants.connectedDevice = null;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey.shade200,
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.createAndPrint, onPress: () {
          if (BluetoothConstants.connectedDevice != null) {
            BluetoothConstants.connectedDevice!.disconnect();
            BluetoothConstants.connectedDevice = null;
          }
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const BottomNavBarScreen()),
          );
        }),
        body: Padding(
          padding: REdgeInsets.all(DSizes.paddingMd),
          child: Column(
            spacing: DSizes.spaceBtwItems.h,
            children: [
              /// width section
              CommonRow(
                title: AppLocalizations.of(context)!.width,
                controller: widthController,
                child: SizedBox(
                  width: 80.w,
                  child: TextFormField(
                    maxLines: 1,
                    maxLength: 3,
                    //readOnly: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    controller: widthController,
                    //enabled: false,
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.grey, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.grey, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: DColors.primary, width: 2),
                      ),
                    ),
                    style: Theme.of(context).textTheme.bodyLarge!,
                    enableInteractiveSelection: false,
                  ),
                ),
              ),

              /// height section
              CommonRow(
                title: AppLocalizations.of(context)!.height,
                controller: heightController,
                child: SizedBox(
                  width: 80.w,
                  child: TextFormField(
                    maxLines: 1,
                    maxLength: 3,
                    //readOnly: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    controller: heightController,
                    //enabled: false,
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.grey, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.grey, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: DColors.primary, width: 2),
                      ),
                    ),
                    style: Theme.of(context).textTheme.bodyLarge!,
                    enableInteractiveSelection: false,
                  ),
                ),
              ),

              /// created label button
              PrimaryButton(
                  height: DSizes.buttonHeight,
                  onPressed: () {
                    if (widthController.text.isEmpty || heightController.text.isEmpty) {
                      DSnackBar.errorSnackBar(
                          title: AppLocalizations.of(context)!.pleaseInputHeightAndWidthValue);
                    } else {
                      final width = double.parse(widthController.text);
                      final height = double.parse(heightController.text);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CreatedLabel(
                                  paperWidth: width.toInt(),
                                  paperHeight: height.toInt(),
                                  selectPrinter: "SDot",
                                )),
                      );
                    }
                  },
                  tittleText: Text(AppLocalizations.of(context)!.createModel)),

              Align(
                  alignment: Alignment.topLeft,
                  child: Text(AppLocalizations.of(context)!.recentUsage,
                      style: Theme.of(context).textTheme.titleSmall)),

              Expanded(
                child: _buildRecentUsage(context.labelDashboardModelProvider.sDotFilteredDataList),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentUsage(List<MainContainerModelClass> containers) {
    return ListView.builder(
      itemCount: containers.length,
      itemBuilder: (context, index) {
        final container = containers[index];
        //final isSelected = container.id == selectedContainerId;

        return InkWell(
          onTap: () async {
            await showEditDeleteBottomSheetDialog(container.id, container.containerWidth,
                container.containerHeight, "Local", container.responsiveWidth, container.responsiveHeight);
          },
          child: Card(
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
    );
  }

  Future<void> showEditDeleteBottomSheetDialog(var containerId, var containerWidth, var containerHeight,
      String platform, double responsiveWidth, double responsiveHeight) async {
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
                          responsiveWidth: responsiveWidth,
                          responsiveHeight: responsiveHeight,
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
                    context.labelDashboardModelProvider.sDotDeleteData(containerId!);
                    setState(() {
                      context.labelDashboardModelProvider.sDotFilteredDataList.removeWhere(
                        (element) => element.id == containerId,
                      );
                    });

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
}
