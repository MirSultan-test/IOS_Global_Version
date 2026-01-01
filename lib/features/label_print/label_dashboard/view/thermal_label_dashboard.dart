import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import '../../created_label/view/created_label.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../common_function/style/slider/slider.dart';
import '../../../../utility/shimmer_loading/shimmer_loading.dart';
import '../../../../common_function/style/card/primary_card.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../../common_function/style/button/card_option_button.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import 'package:com.grozziie.printer/common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/provider/label_dashboard_provider.dart';

class ThermalLabelDashboardScreen extends StatefulWidget {
  const ThermalLabelDashboardScreen({super.key});

  @override
  State<ThermalLabelDashboardScreen> createState() => _ThermalLabelDashboardScreenState();
}

class _ThermalLabelDashboardScreenState extends State<ThermalLabelDashboardScreen> {
  @override
  void initState() {
    context.thermalLabelPaperSizeProvider.initData();
    context.labelDashboardModelProvider.fetchLoadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: DAppBar.appBar(
          context,
          'Thermal ${AppLocalizations.of(context)!.labelPrint}',
          onPress: () => Navigator.pushNamed(context, RouteNames.mainScreen),
        ),
        body: Padding(
          padding: REdgeInsets.all(DSizes.paddingMd),
          child: Column(
            spacing: DSizes.spaceBtwItems,
            children: [
              /// Slider Image section
              Consumer<ProductRepository>(
                builder: (context, value, child) {
                  return SizedBox(
                    height: 0.2.sh,
                    child: value.isLoading
                        ? ShimmerLoading(
                            height: 0.2.sh,
                          )
                        : CommonSlider(
                            imageUrls: value.thermalSliderImage,
                            imageUrlsLink: value.thermalSliderProductLink,
                            mark: value.thermalLinkMark),
                  );
                },
              ),

              /// Menu section
              SizedBox(
                  height: 0.1.sh,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      CardOptionButton(
                        imagePath: 'assets/home/model.png',
                        title: AppLocalizations.of(context)!.model,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RouteNames.thermalLabelModelScreen,
                          );
                        },
                      ),
                      CardOptionButton(
                        imagePath: 'assets/home/created_label.png',
                        title: AppLocalizations.of(context)!.createLabel,
                        onTap: () {
                          Navigator.pushNamed(context, RouteNames.thermalLabelPaperSizeScreen);
                        },
                      ),
                    ],
                  )),

              /// local save data
              SizedBox(
                height: 0.5.sh,
                child: Consumer<LabelDashboardProvider>(
                  builder: (context, thermalValue, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.recentUsage,
                            style: Theme.of(context).textTheme.titleSmall),
                        SizedBox(height: DSizes.spaceBtwItems),
                        Expanded(
                          child: ListView.builder(
                            itemCount: thermalValue.thermalFilteredDataList.reversed.toList().length,
                            itemBuilder: (context, index) {
                              final containerId = thermalValue.thermalFilteredDataList[index].id;
                              final containerWidth =
                                  thermalValue.thermalFilteredDataList[index].containerWidth;
                              final containerHeight =
                                  thermalValue.thermalFilteredDataList[index].containerHeight;
                              double getResponsiveWidth =
                                  thermalValue.thermalFilteredDataList[index].responsiveWidth;
                              double getResponsiveHeight =
                                  thermalValue.thermalFilteredDataList[index].responsiveHeight;
                              return PrimaryCard(
                                height: 100.h,
                                child: Center(
                                  child: ListTile(
                                    leading: thermalValue
                                                .thermalFilteredDataList[index].containerImageBitmapData !=
                                            null
                                        ? SizedBox(
                                            width: 100.w,
                                            child: Image.memory(thermalValue
                                                .thermalFilteredDataList[index].containerImageBitmapData!))
                                        : const Icon(Icons.image_not_supported, size: 50),
                                    title: Text(
                                        '${AppLocalizations.of(context)!.name}: ${thermalValue.thermalFilteredDataList[index].containerName}',
                                        style: Theme.of(context).textTheme.bodyMedium),
                                    subtitle: Text(
                                        '${AppLocalizations.of(context)!.size}: ${thermalValue.thermalFilteredDataList[index].containerWidth} * ${thermalValue.thermalFilteredDataList[index].containerHeight}'),
                                    onTap: () async {
                                      int maxWidth = context
                                              .thermalLabelPaperSizeProvider.selectedPrinterModel?.maxWidth ??
                                          0;
                                      int maxHeight = context
                                              .thermalLabelPaperSizeProvider.selectedPrinterModel?.maxHight ??
                                          0;

                                      if (containerWidth > maxWidth || containerHeight > maxHeight) {
                                        DSnackBar.informationSnackBar(title: 'Wrong Size');
                                        return;
                                      }
                                      PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        height: 250.h,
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
                                                            selectPlatform: "Local",
                                                            mainContainerId: containerId,
                                                            paperWidth: containerWidth,
                                                            paperHeight: containerHeight,
                                                            responsiveWidth: getResponsiveWidth,
                                                            responsiveHeight: getResponsiveHeight,
                                                          )),
                                                );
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
                                                bool confirmDelete = await CustomAlertDialog()
                                                    .showDeleteWarningDialog(context);
                                                if (confirmDelete) {
                                                  thermalValue.thermalDeleteData(containerId!);
                                                  Navigator.pop(context);
                                                }
                                              },
                                            ),
                                            const Divider(color: Colors.grey, height: 4),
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
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
