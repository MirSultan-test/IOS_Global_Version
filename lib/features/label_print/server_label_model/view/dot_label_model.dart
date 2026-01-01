import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../common_function/style/card/primary_card.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/global_variable.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../utility/shimmer_loading/card_list_shimmer.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import '../../../../data_layer/server/model/label_print/widget_model/server_main_container_table.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/view/widgets/search_bar.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/provider/server_label_model_provider.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/view/widgets/category_navigation.dart';

import '../../../authentication/signing/provider/signing_provider.dart';
import '../../created_label/view/created_label.dart';

class DotLabelModelScreen extends StatefulWidget {
  const DotLabelModelScreen({super.key});

  @override
  State<DotLabelModelScreen> createState() => _DotLabelModelScreenState();
}

class _DotLabelModelScreenState extends State<DotLabelModelScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.serverLabelModelProvider.fetchData(printerType: "Dot");
      context.serverLabelModelProvider.updateSelectedIndex(index: 0, printerType: "Dot");
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, 'Dot ${AppLocalizations.of(context)!.modelNumber}'),
      body: Padding(
        padding: const EdgeInsets.all(DSizes.paddingMd),
        child: Consumer<ServerLabelModelProvider>(
          builder: (context, serverValue, child) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DSizes.spaceBtwItems,
                children: [
                  SearchBarWidget(
                      onChanged: (String value) => serverValue.searchLabels(printerType: 'Dot', query: value)),
                  SizedBox(
                    height: 0.8.sh,
                    child: Row(
                      children: [
                        Expanded(
                            flex: 1,
                            child: CategoryNavigation(
                              onDestinationSelected: (index) {
                                serverValue.updateSelectedIndex(index: index, printerType: 'Dot');
                              },
                            )),
                        Expanded(
                          flex: 3,
                          child: serverValue.isLoading
                              ? CardListShimmer(height: 110.h, itemCount: 8)
                              : serverValue.dotFilteredDataList.isEmpty
                                  ? Center(child: Text('No Data Available'))
                                  : ListView.builder(
                                      padding: EdgeInsets.only(bottom: 50.h),
                                      itemCount: serverValue.dotFilteredDataList.length,
                                      itemBuilder: (context, index) {
                                        ServerMainContainerTableModel label = serverValue.dotFilteredDataList[index];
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
                                              onTap: () async {
                                                final (height, index) =
                                                    await getDotSelectPaperSize(label.containerHeight.toDouble());
                                                dotSelectPaperIndex = index;
                                                dotSelectPaperSize = height;
                                                print("Matched Height: $height, Index: $index");

                                                if (!context.mounted) return;
                                                PrimaryBottomSheet.showBottomSheet(
                                                  context: context,
                                                  height: 210.h,
                                                  bottomTitle: Text("Dot ${AppLocalizations.of(context)!.labelPrint}",
                                                      style: Theme.of(context).textTheme.titleSmall),
                                                  widget: Column(
                                                    children: [
                                                      const Divider(color: Colors.grey, height: 4),
                                                      ListTile(
                                                        contentPadding:
                                                            EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                                                        leading: const Icon(Icons.edit, color: DColors.primary),
                                                        title: Text(AppLocalizations.of(context)!.edit,
                                                            style: Theme.of(context).textTheme.labelSmall),
                                                        onTap: () {
                                                          Navigator.pop(context);
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => CreatedLabel(
                                                                selectPrinter: "Dot",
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
                                                                      mainContainerId: label.id!, printerType: 'Dot');
                                                                  if (!context.mounted) return;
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
