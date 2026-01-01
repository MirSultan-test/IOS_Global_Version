import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/view/created_label.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/view/widgets/common_row.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/provider/label_paper_size_provider.dart';

class ThermalLabelPaperSize extends StatelessWidget {
  const ThermalLabelPaperSize({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.createLabel),
      body: Consumer<ThermalLabelPaperSizeProvider>(
        builder: (context, printSizeProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(DSizes.paddingMd),
            child: SingleChildScrollView(
              child: Column(
                spacing: DSizes.spaceBtwItems,
                children: [
                  /// select printer model section
                  InkWell(
                    onTap: () async {
                      await printSizeProvider.initData();
                    },
                    child: CommonRow(
                        title: AppLocalizations.of(context)!.printer,
                        child: Row(
                          children: [
                            Text(
                              printSizeProvider.selectedPrinterModel != null
                                  ? printSizeProvider.selectedPrinterModel!.modelNo.toString()
                                  : AppLocalizations.of(context)!.selectPrinterDevice,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 15, color: Colors.black54)
                          ],
                        )),
                  ),

                  /// width section
                  CommonRow(
                    title: AppLocalizations.of(context)!.width,
                    controller: printSizeProvider.widthController,
                    onChange: (value) {
                      int enteredWidth = int.tryParse(value.toString()) ?? 0;
                      int maxWidth = printSizeProvider.selectedPrinterModel?.maxWidth ?? 0;

                      if (enteredWidth > maxWidth) {
                        printSizeProvider.widthController.text =
                            printSizeProvider.selectedPrinterModel?.defaultWidth?.toString() ?? '';
                        printSizeProvider.widthText = printSizeProvider.selectedPrinterModel?.defaultWidth ?? 0;
                      } else {
                        printSizeProvider.widthText = enteredWidth;
                      }
                    },
                  ),

                  /// height section
                  CommonRow(
                    title: AppLocalizations.of(context)!.height,
                    controller: printSizeProvider.heightController,
                    onChange: (value) {
                      int enteredHeight = int.tryParse(value.toString()) ?? 0;
                      int maxHeight = printSizeProvider.selectedPrinterModel?.maxHight ?? 0;

                      if (enteredHeight > maxHeight) {
                        printSizeProvider.heightController.text =
                            printSizeProvider.selectedPrinterModel?.defaultHight?.toString() ?? '';
                        printSizeProvider.heightText = printSizeProvider.selectedPrinterModel?.defaultHight ?? 0;
                      } else {
                        printSizeProvider.heightText = enteredHeight;
                      }
                    },
                  ),

                  /// created label button
                  PrimaryButton(
                      height: DSizes.buttonHeight,
                      onPressed: () {
                        final widthText = printSizeProvider.widthController.text;
                        final heightText = printSizeProvider.heightController.text;

                        if (widthText.isEmpty || heightText.isEmpty) {
                          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseInputHeightAndWidthValue);
                          return;
                        }

                        final width = double.tryParse(widthText) ?? 0;
                        final height = double.tryParse(heightText) ?? 0;
                        if (width <= 0 || height <= 0) {
                          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseInputHeightAndWidthValue);
                          return;
                        }

                        Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreatedLabel(
                                selectPrinter: "Thermal",
                                paperWidth: printSizeProvider.widthText,
                                paperHeight: printSizeProvider.heightText,
                              ),
                            ));
                      },
                      tittleText: Text(AppLocalizations.of(context)!.createLabel))
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
