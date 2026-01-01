import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../paper_size/view/widgets/common_row.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../paper_size/provider/dot_label_paper_size_provider.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';

class DotBar {
  static PreferredSizeWidget dotAppBar({required BuildContext context, required void Function()? onPressed}) => AppBar(
        backgroundColor: const Color(0xffFFFFFF),
        automaticallyImplyLeading: false,
        title: Consumer<DashboardProvider>(
          builder: (context, dashProvider, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                    width: 30.w,
                    child: IconButton(onPressed: onPressed, icon: const Icon(Icons.arrow_back_ios), color: Colors.grey)),

                Text(
                  '$mainPaperWidth X $mainPaperHeight mm',
                  style: Theme.of(context).textTheme.bodyLarge!,
                  textAlign: TextAlign.center,
                ),

                /// Edit section
                SizedBox(
                  width: 30.w,
                  child: IconButton(
                    icon: const Icon(Icons.edit),
                    color: Colors.grey,
                    onPressed: () async {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return Consumer<DotLabelPaperSizeProvider>(
                            builder: (context, dotLabel, child) {
                              return PopScope(
                                canPop: false,
                                onPopInvokedWithResult: (didPop, result) async {
                                  if (!didPop) {
                                    dotLabel.updatePaperSize(mainPaperWidth, mainPaperHeight);
                                  }
                                },
                                child: AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                                  backgroundColor: Colors.white,
                                  title: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      Text(AppLocalizations.of(context)!.editSize, style: Theme.of(context).textTheme.titleLarge),
                                      const SizedBox(height: DSizes.spaceBtwItems),

                                      /// select printer height
                                      SizedBox(
                                        height: 40.h,
                                        child: CommonRow(
                                            title: AppLocalizations.of(context)!.printer,
                                            child: InkWell(
                                              onTap: () => dotLabel.showPickerDialog(context),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    dotLabel.selectedPaperHeight,
                                                    style: Theme.of(context).textTheme.bodyLarge,
                                                  ),
                                                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54)
                                                ],
                                              ),
                                            )),
                                      ),
                                      const SizedBox(height: DSizes.spaceBtwItems),

                                      /// Width section
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(AppLocalizations.of(context)!.width, style: Theme.of(context).textTheme.bodyLarge),
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: 160.w,
                                                height: 40.h,
                                                child: TextFormField(
                                                  maxLength: 3,
                                                  controller: dotLabel.widthController,
                                                  keyboardType: TextInputType.number,
                                                  textAlign: TextAlign.center,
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
                                                      borderSide: const BorderSide(color: DColors.primary, width: 2),
                                                    ),
                                                  ),
                                                  style: Theme.of(context).textTheme.bodyLarge!,
                                                  enableInteractiveSelection: false,
                                                  onChanged: (value) {
                                                    int enteredWidth = int.tryParse(value.toString()) ?? 0;
                                                    if (enteredWidth > 203) {
                                                      dotLabel.widthController.text = '203';
                                                      dotLabel.widthController.selection = TextSelection.fromPosition(
                                                          TextPosition(offset: dotLabel.widthController.text.length));
                                                      DSnackBar.errorSnackBar(
                                                          title: AppLocalizations.of(context)!.pleaseInputHeightAndWidthValue);
                                                      mainPaperWidth = int.parse(dotLabel.widthController.text);
                                                      return;
                                                    }
                                                    mainPaperWidth = enteredWidth;
                                                  },
                                                ),
                                              ),
                                              SizedBox(width: 6.w),
                                              Text('mm', style: Theme.of(context).textTheme.bodyLarge),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: DSizes.spaceBtwItems),

                                      /// Height section
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(AppLocalizations.of(context)!.height,
                                              style: Theme.of(context).textTheme.bodyLarge),
                                          Row(
                                            children: [
                                              SizedBox(
                                                height: 40.h,
                                                width: 160.w,
                                                child: TextFormField(
                                                  maxLength: 3,
                                                  controller: dotLabel.heightController,
                                                  keyboardType: TextInputType.number,
                                                  textAlign: TextAlign.center,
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
                                                      borderSide: const BorderSide(color: DColors.primary, width: 2),
                                                    ),
                                                  ),
                                                  style: Theme.of(context).textTheme.bodyLarge!,
                                                  enableInteractiveSelection: false,
                                                  onChanged: (value) {
                                                    int enteredHeight = int.tryParse(value.toString()) ?? 0;

                                                    String apiHeight = dotLabel.selectedPaperHeight.split('mm')[0];
                                                    double getHeight1 = double.tryParse(apiHeight) ?? 0.0;
                                                    int getHeight = getHeight1.toInt();

                                                    if (enteredHeight > getHeight - 5) {
                                                      final height = getHeight;
                                                      dotLabel.heightController.text = (height - 5).toString();
                                                      dotLabel.heightController.selection = TextSelection.fromPosition(
                                                          TextPosition(offset: dotLabel.heightController.text.length));
                                                      DSnackBar.errorSnackBar(title: " You can't enter ${getHeight - 5} above");
                                                      mainPaperHeight = int.parse(dotLabel.heightController.text);
                                                      return;
                                                    }

                                                    mainPaperHeight = enteredHeight;
                                                  },
                                                ),
                                              ),
                                              SizedBox(width: 6.w),
                                              Text('mm', style: Theme.of(context).textTheme.bodyLarge),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    PrimaryButton(
                                      height: DSizes.buttonHeight,
                                      tittleText: Text(AppLocalizations.of(context)!.confirm),
                                      onPressed: () async {
                                        if (mainPaperWidth <= 0 || mainPaperHeight <= 0) {
                                          DSnackBar.errorSnackBar(
                                              title: AppLocalizations.of(context)!.pleaseInputHeightAndWidthValue);
                                          return;
                                        }
                                        Navigator.pop(context);
                                        dashProvider.calculateLabelDimensions(
                                          context: context,
                                          paperWidth: mainPaperWidth.toInt(),
                                          paperHeight: mainPaperHeight.toInt(),
                                        );
                                      },
                                    )
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      );
}
