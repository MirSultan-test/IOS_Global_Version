import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../created_label/view/created_label.dart';
import '../provider/dot_label_paper_size_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/view/widgets/common_row.dart';

class DotLabelPaperSize extends StatelessWidget {
  const DotLabelPaperSize({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.createLabel),
      body: Padding(
        padding: REdgeInsets.all(DSizes.paddingMd),
        child: Consumer<DotLabelPaperSizeProvider>(
          builder: (context, dotLabel, child) {
            return Column(
              children: [
                /// Select Paper Size height
                CommonRow(
                    title: AppLocalizations.of(context)!.printer,
                    child: InkWell(
                      onTap: () => dotLabel.showPickerDialog(context),
                      child: Row(
                        children: [
                          Text(
                            dotLabel.selectedPaperHeight.toString(),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 15,
                            color: Colors.black54,
                          )
                        ],
                      ),
                    )),

                SizedBox(height: DSizes.spaceBtwItems.h),

                /// width section
                CommonRow(
                  title: AppLocalizations.of(context)!.width,
                  controller: dotLabel.widthController,
                  readOnly: false,
                  onChange: (value) {
                    int enteredWidth = int.tryParse(value.toString()) ?? 0;
                    if (enteredWidth > 203) {
                      dotLabel.widthController.text = '203';
                      dotLabel.widthController.selection =
                          TextSelection.fromPosition(TextPosition(offset: dotLabel.widthController.text.length));
                      DSnackBar.errorSnackBar(title: 'You can not input above the 203');
                    }
                  },
                ),
                SizedBox(height: DSizes.spaceBtwItems.h),

                /// height section
                CommonRow(
                  title: AppLocalizations.of(context)!.height,
                  controller: dotLabel.heightController,
                  readOnly: false,
                  onChange: (value) {
                    int enteredHeight = int.tryParse(value.toString()) ?? 0;

                    String apiHeight = dotLabel.selectedPaperHeight.split('mm')[0];
                    double getHeight1 = double.tryParse(apiHeight) ?? 0.0;
                    int getHeight = getHeight1.toInt();

                    if (enteredHeight > getHeight) {
                      dotLabel.heightController.text = getHeight.toString();
                      dotLabel.heightController.selection =
                          TextSelection.fromPosition(TextPosition(offset: dotLabel.heightController.text.length));
                      DSnackBar.errorSnackBar(title: 'You can not input above the 279');
                    }
                  },
                ),
                SizedBox(height: DSizes.spaceBtwItems.h),

                /// created label button
                PrimaryButton(
                    height: DSizes.buttonHeight,
                    onPressed: () {
                      final widthText = dotLabel.widthController.text;
                      final heightText = dotLabel.heightController.text;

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
                              paperWidth: width.toInt(), paperHeight: height.toInt(), selectPrinter: "Dot"),
                        ),
                      );
                    },
                    tittleText: Text(AppLocalizations.of(context)!.createLabel))
              ],
            );
          },
        ),
      ),
    );
  }
}
