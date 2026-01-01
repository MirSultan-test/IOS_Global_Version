import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../authentication/signing/provider/signing_provider.dart';
import '../../created_label/view/created_label.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../common_function/style/card/primary_card.dart';
import '../../../../utility/shimmer_loading/card_list_shimmer.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import '../../../../data_layer/server/model/label_print/widget_model/server_main_container_table.dart';
import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/features/label_print//server_label_model/view/widgets/search_bar.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/provider/server_label_model_provider.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/view/widgets/category_navigation.dart';

class ThermalLabelModelScreen extends StatefulWidget {
  const ThermalLabelModelScreen({super.key});

  @override
  State<ThermalLabelModelScreen> createState() => _ThermalLabelModelScreenState();
}

class _ThermalLabelModelScreenState extends State<ThermalLabelModelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.serverLabelModelProvider.fetchData(printerType: "Thermal");
      context.serverLabelModelProvider.updateSelectedIndex(index: 0, printerType: "Thermal");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, 'Thermal ${AppLocalizations.of(context)!.modelNumber}'),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingMd),
        child: Consumer<ServerLabelModelProvider>(
          builder: (context, serverValue, child) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DSizes.spaceBtwItems,
                children: [
                  /// search
                  SearchBarWidget(
                      onChanged: (String value) => serverValue.searchLabels(printerType: 'Thermal', query: value)),

                  SizedBox(
                    height: 0.8.sh,
                    child: Row(
                      children: [
                        Expanded(
                            flex: 1,
                            child: CategoryNavigation(
                              onDestinationSelected: (index) {
                                serverValue.updateSelectedIndex(index: index, printerType: 'Thermal');
                              },
                            )),
                        Expanded(
                          flex: 4,
                          child: serverValue.isLoading
                              ? CardListShimmer(height: 110.h, itemCount: 8)
                              : serverValue.thermalFilteredDataList.isEmpty
                                  ? Center(child: Text('No Data Available'))
                                  : ListView.builder(
                                      padding: EdgeInsets.only(bottom: 50.h),
                                      itemCount: serverValue.thermalFilteredDataList.length,
                                      itemBuilder: (context, index) {
                                        ServerMainContainerTableModel label =
                                            serverValue.thermalFilteredDataList[index];
                                        final getResponsiveWidth = label.responsiveWidth ?? 0;
                                        final getResponsiveHeight = label.responsiveHeight ?? 0;
                                        return PrimaryCard(
                                          height: 100.h,
                                          child: Center(
                                            child: ListTile(
                                              leading: label.containerImageBitmapData != null
                                                  ? Image.memory(label.containerImageBitmapData!, width: 80.w)
                                                  : const Icon(Icons.image_not_supported),
                                              title: Text(label.containerName,
                                                  style: Theme.of(context).textTheme.bodyMedium),
                                              subtitle:
                                                  Text("Size: ${label.containerWidth} x ${label.containerHeight}"),
                                              onTap: () {
                                                PrimaryBottomSheet.showBottomSheet(
                                                  context: context,
                                                  height: 214.h,
                                                  bottomTitle: Text(
                                                      "Thermal ${AppLocalizations.of(context)!.labelPrint}",
                                                      style: Theme.of(context).textTheme.titleSmall),
                                                  widget: Column(
                                                    children: [
                                                      const Divider(color: Colors.grey, height: 4),
                                                      ListTile(
                                                        contentPadding:
                                                            REdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                                        leading: const Icon(Icons.edit, color: DColors.primary),
                                                        title: Text(AppLocalizations.of(context)!.edit,
                                                            style: Theme.of(context).textTheme.labelSmall),
                                                        onTap: () {
                                                          Navigator.pop(context);
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => CreatedLabel(
                                                                selectPrinter: "Thermal",
                                                                selectPlatform: "Server",
                                                                mainContainerId: label.id!,
                                                                paperWidth: label.containerWidth,
                                                                paperHeight: label.containerHeight,
                                                                responsiveWidth: getResponsiveWidth,
                                                                responsiveHeight: getResponsiveHeight,
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      const Divider(color: Colors.grey, height: 4),
                                                      isAdmin
                                                          ? ListTile(
                                                              leading: const Icon(Icons.delete, color: Colors.red),
                                                              title: Text(AppLocalizations.of(context)!.delete,
                                                                  style: const TextStyle(color: Colors.red)),
                                                              onTap: () async {
                                                                bool confirmDelete = await CustomAlertDialog()
                                                                    .showDeleteWarningDialog(context);
                                                                if (confirmDelete) {
                                                                  serverValue.deleteServerWidgetItem(
                                                                      mainContainerId: label.id!,
                                                                      printerType: 'Thermal');
                                                                  Navigator.pop(context);
                                                                }
                                                              },
                                                            )
                                                          : SizedBox.shrink(),
                                                    ],
                                                  ),
                                                );
                                              },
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
              ),
            );
          },
        ),
      ),
    );
  }
}
