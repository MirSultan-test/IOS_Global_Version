import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../utility/constants/global_variable.dart';
import '../../../../utility/default_sizes/sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../../common_function/style/slider/slider.dart';
import '../../../../common_function/style/card/primary_card.dart';
import '../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../utility/shimmer_loading/shimmer_loading.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import '../../../../common_function/style/button/card_option_button.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/created_label.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/provider/label_dashboard_provider.dart';

class DotLabelDashboardScreen extends StatefulWidget {
  const DotLabelDashboardScreen({super.key});

  @override
  State<DotLabelDashboardScreen> createState() => _DotLabelDashboardScreenState();
}

class _DotLabelDashboardScreenState extends State<DotLabelDashboardScreen> {
  @override
  void initState() {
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
          'Dot ${AppLocalizations.of(context)!.labelPrint}',
          onPress: () => Navigator.pushNamed(context, RouteNames.mainScreen),
        ),
        body: Padding(
          padding: REdgeInsets.all(DSizes.paddingMd),
          child: Column(
            spacing: DSizes.spaceBtwItems,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Slider Image section
              Consumer<ProductRepository>(
                builder: (context, value, child) {
                  return SizedBox(
                    height: 0.2.sh,
                    child: value.isLoading
                        ? ShimmerLoading(height: 0.2.sh)
                        : CommonSlider(
                            imageUrls: value.dotSliderImage,
                            imageUrlsLink: value.dotSliderProductLink,
                            mark: value.dotLLinkMark),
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
                        Navigator.pushNamed(context, RouteNames.dotLabelModelScreen);
                      },
                    ),
                    CardOptionButton(
                      imagePath: 'assets/home/created_label.png',
                      title: AppLocalizations.of(context)!.createLabel,
                      onTap: () {
                        Navigator.pushNamed(context, RouteNames.dotLabelPaperSizeScreen);
                      },
                    ),
                  ],
                ),
              ),

              /// local save data
              SizedBox(
                height: 0.5.sh,
                child: Consumer<LabelDashboardProvider>(
                  builder: (context, dotValue, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.recentUsage, style: Theme.of(context).textTheme.titleSmall),
                        SizedBox(height: DSizes.spaceBtwItems),
                        Expanded(
                          child: ListView.builder(
                            itemCount: dotValue.dotFilteredDataList.length,
                            itemBuilder: (context, index) {
                              final containerId = dotValue.dotFilteredDataList[index].id;
                              final containerWidth = dotValue.dotFilteredDataList[index].containerWidth;
                              final containerHeight = dotValue.dotFilteredDataList[index].containerHeight;
                              final getResponsiveWidth = dotValue.dotFilteredDataList[index].responsiveWidth;
                              final getResponsiveHeight = dotValue.dotFilteredDataList[index].responsiveHeight;
                              return PrimaryCard(
                                height: 100.h,
                                child: Center(
                                  child: ListTile(
                                    leading: dotValue.dotFilteredDataList[index].containerImageBitmapData != null
                                        ? SizedBox(
                                            width: 100.w,
                                            child: Image.memory(
                                                dotValue.dotFilteredDataList[index].containerImageBitmapData!))
                                        : const Icon(Icons.image_not_supported, size: 50),
                                    title: Text(
                                        '${AppLocalizations.of(context)!.name}: ${dotValue.dotFilteredDataList[index].containerName}',
                                        style: Theme.of(context).textTheme.bodyMedium),
                                    subtitle: Text(
                                        '${AppLocalizations.of(context)!.size}: ${dotValue.dotFilteredDataList[index].containerWidth} * ${dotValue.dotFilteredDataList[index].containerHeight}'),
                                    onTap: () async {
                                      final (height, index) = await getDotSelectPaperSize(containerHeight.toDouble());
                                      dotSelectPaperIndex = index;
                                      dotSelectPaperSize = height;
                                      print("Matched Height: $height, Index: $index");

                                      if (!context.mounted) return;
                                      PrimaryBottomSheet.showBottomSheet(
                                        context: context,
                                        height: 250.h,
                                        bottomTitle: Text("Dot ${AppLocalizations.of(context)!.labelPrint}",
                                            style: Theme.of(context).textTheme.titleSmall),
                                        widget: Column(
                                          children: [
                                            const Divider(color: Colors.grey, height: 4),
                                            ListTile(
                                              contentPadding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                              leading: const Icon(Icons.edit, color: DColors.primary),
                                              title: Text(AppLocalizations.of(context)!.edit,
                                                  style: Theme.of(context).textTheme.labelSmall),
                                              onTap: () {
                                                Navigator.pushReplacement(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => CreatedLabel(
                                                      selectPlatform: 'Local',
                                                      mainContainerId: containerId,
                                                      paperWidth: containerWidth,
                                                      paperHeight: containerHeight,
                                                      selectPrinter: "Dot",
                                                      responsiveWidth: getResponsiveWidth,
                                                      responsiveHeight: getResponsiveHeight,
                                                    ),
                                                  ),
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
                                                bool confirmDelete =
                                                    await CustomAlertDialog().showDeleteWarningDialog(context);
                                                if (confirmDelete) {
                                                  dotValue.dotDeleteData(containerId!);
                                                  if (!context.mounted) return;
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
