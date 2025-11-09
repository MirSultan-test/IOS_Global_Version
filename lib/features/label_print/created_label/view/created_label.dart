import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:flutter/material.dart';
import '../../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../../utility/constants/colors.dart';
import '../../../authentication/signing/provider/signing_provider.dart';
import '../../paper_size/provider/dot_label_paper_size_provider.dart';
import '../provider/multiple_widget_provider.dart';
import 'app_bar/dot_app_bar.dart';
import 'menu_widgets/menu_screen.dart';
import 'package:provider/provider.dart';
import 'dashboard/dashboard_screen.dart';
import '../provider/widgets_provider/shape_provider.dart';
import 'bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../../../utility/constants/global_variable.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../provider/widgets_provider/background_images_provider.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/common_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/scan_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/text_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/time_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/line_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/table_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/emoji_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/qrcode_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/barcode_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/data_save_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/image_take_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/serial_number_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/local_background_provider.dart';

class CreatedLabel extends StatefulWidget {
  final int? mainContainerId;
  final int paperWidth;
  final int paperHeight;
  final double? responsiveWidth;
  final double? responsiveHeight;
  final String? selectPlatform;
  final String? selectPrinter;
  const CreatedLabel({
    super.key,
    this.mainContainerId,
    required this.paperWidth,
    required this.paperHeight,
    this.responsiveWidth,
    this.responsiveHeight,
    this.selectPlatform,
    this.selectPrinter,
  });

  @override
  State<CreatedLabel> createState() => _CreatedLabelState();
}

class _CreatedLabelState extends State<CreatedLabel> {
  @override
  void initState() {
    getAllWidgetData();
    super.initState();
  }

  Future<void> getAllWidgetData() async {
    mainContainerId = widget.mainContainerId ?? 0;
    mainPaperWidth = widget.paperWidth;
    mainPaperHeight = widget.paperHeight;
    selectPlatform = widget.selectPlatform ?? "";
    selectPrinter = widget.selectPrinter ?? "";

    if (widget.selectPlatform == 'Local' || widget.selectPlatform == 'Server') {
      if (widget.mainContainerId != null) {
        context.dataSaveProvider
            .retrieveAllWidgetContainers(context, widget.mainContainerId!, widget.responsiveWidth!, widget.responsiveHeight!);
      }
      Provider.of<DotLabelPaperSizeProvider>(context, listen: false).updatePaperSize(widget.paperWidth, widget.paperHeight);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BackgroundImagesProvider>(
      builder: (context, value, child) {
        return Scaffold(
          appBar: widget.selectPrinter == "Dot"
              ? DotBar.dotAppBar(
                  context: context,
                  onPressed: () {
                    widget.selectPlatform == 'Local' || (widget.selectPlatform == 'Server' && isAdmin)
                        ? PrimaryBottomSheet.showBottomSheet(
                            context: context,
                            height: 210.h,
                            widget: Column(
                              children: [
                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      (selectPlatform == 'Server' && isAdmin)
                                          ? context.dashBoardProvider.updatedInServer(context)
                                          : context.dashBoardProvider.updatedInLocal(context);
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.update,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),
                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      context.commonProvider.clearAllBorder();
                                      await Future.delayed(const Duration(seconds: 1));

                                      if (selectPlatform == 'Local') {
                                        context.dashBoardProvider.saveInLocal(context);
                                      } else if (selectPlatform == 'Server') {
                                        context.dashBoardProvider.saveInServer(context);
                                      }
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.saveAs,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),

                                /// cancel button
                                SizedBox(
                                  width: double.infinity,
                                  height: DSizes.buttonHeight,
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: TextButton(
                                      onPressed: () async {
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        await context.dashBoardProvider.cleanAllList();
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.cancel,
                                        style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : PrimaryBottomSheet.showBottomSheet(
                            context: context,
                            height: 180.h,
                            widget: Column(
                              children: [
                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      context.commonProvider.clearAllBorder();
                                      await Future.delayed(const Duration(seconds: 1));
                                      !isAdmin
                                          ? context.dashBoardProvider.saveInLocal(context)
                                          : context.dashBoardProvider.saveInServer(context);
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.save,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),

                                /// cancel button
                                SizedBox(
                                  width: double.infinity,
                                  height: DSizes.buttonHeight,
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: TextButton(
                                      onPressed: () async {
                                        await context.dashBoardProvider.cleanAllList();
                                        if (!context.mounted) return;

                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.cancel,
                                        style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                  })
              : DAppBar.appBar(
                  context,
                  '$mainPaperWidth * $mainPaperHeight mm',
                  onPress: () {
                    widget.selectPlatform == 'Local' || (widget.selectPlatform == 'Server' && isAdmin)
                        ? PrimaryBottomSheet.showBottomSheet(
                            context: context,
                            height: 210.h,
                            widget: Column(
                              children: [
                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      (selectPlatform == 'Server' && isAdmin)
                                          ? context.dashBoardProvider.updatedInServer(context)
                                          : context.dashBoardProvider.updatedInLocal(context);
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.update,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),

                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      context.commonProvider.clearAllBorder();
                                      await Future.delayed(const Duration(seconds: 1));

                                      if (selectPlatform == 'Local') {
                                        context.dashBoardProvider.saveInLocal(context);
                                      } else if (selectPlatform == 'Server') {
                                        context.dashBoardProvider.saveInServer(context);
                                      }
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.saveAs,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),

                                /// cancel button
                                SizedBox(
                                  width: double.infinity,
                                  height: DSizes.buttonHeight,
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: TextButton(
                                      onPressed: () async {
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                        await context.dashBoardProvider.cleanAllList();
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.cancel,
                                        style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : PrimaryBottomSheet.showBottomSheet(
                            context: context,
                            height: 180.h,
                            widget: Column(
                              children: [
                                SizedBox(
                                  height: DSizes.buttonHeight,
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      context.commonProvider.clearAllBorder();
                                      await Future.delayed(const Duration(seconds: 1));
                                      !isAdmin
                                          ? context.dashBoardProvider.saveInLocal(context)
                                          : context.dashBoardProvider.saveInServer(context);
                                    },
                                    icon: const Icon(Icons.save, size: 24, color: Colors.white),
                                    label: Text(AppLocalizations.of(context)!.save,
                                        style: Theme.of(context).textTheme.labelLarge!.apply(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(height: DSizes.spaceBtwItems),

                                /// cancel button
                                SizedBox(
                                  width: double.infinity,
                                  height: DSizes.buttonHeight,
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: TextButton(
                                      onPressed: () async {
                                        await context.dashBoardProvider.cleanAllList();
                                        if (!context.mounted) return;

                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)!.cancel,
                                        style: TextStyle(fontSize: 16.sp, color: DColors.primary),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                  },
                ),
          body: Consumer<MultipleWidgetProvider>(
            builder: (context, value, child) {
              return Consumer<LocalBackgroundProvider>(
                builder: (context, localBackground, child) {
                  return Consumer<DataSaveProvider>(
                    builder: (context, value, child) {
                      return Consumer<CommonFunctionProvider>(
                        builder: (context, commonProvider, child) {
                          return Consumer<TextEditingProvider>(
                            builder: (context, textProvider, child) {
                              return Consumer<BarcodeProvider>(
                                builder: (context, barcodeProvider, child) {
                                  return Consumer<QrCodeProvider>(
                                    builder: (context, qrProvider, child) {
                                      return Consumer<TableProvider>(
                                        builder: (context, tableProvider, child) {
                                          return Consumer<ImageTakeProvider>(
                                            builder: (context, imageProvider, child) {
                                              return Consumer<ScanProvider>(
                                                builder: (context, scanProvider, child) {
                                                  return Consumer<TimeDatePickerProvider>(
                                                    builder: (context, timeProvider, child) {
                                                      return Consumer<EmojiProvider>(
                                                        builder: (context, emojiProvider, child) {
                                                          return Consumer<SerialNumberProvider>(
                                                            builder: (context, serialNumberProvider, child) {
                                                              return Consumer<ShapeProvider>(
                                                                builder: (context, shapeProvider, child) {
                                                                  return Consumer<LineProvide>(
                                                                    builder: (context, lineProvider, child) {
                                                                      return Consumer<BackgroundImagesProvider>(
                                                                        builder: (context, backProvider, child) {
                                                                          return Column(
                                                                            children: [
                                                                              /// Dashboard
                                                                              DashboardScreen(
                                                                                paperWidth: widget.paperWidth,
                                                                                paperHeight: widget.paperHeight,
                                                                              ),

                                                                              /// **Menu Option**
                                                                              MenuScreen(),
                                                                            ],
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                  );
                                                                },
                                                              );
                                                            },
                                                          );
                                                        },
                                                      );
                                                    },
                                                  );
                                                },
                                              );
                                            },
                                          );
                                        },
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
          bottomNavigationBar: const DBottomNavigationBar(),
        );
      },
    );
  }
}
