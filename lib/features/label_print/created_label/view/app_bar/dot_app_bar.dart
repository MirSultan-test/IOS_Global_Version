import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../utility/constants/colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../../../common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/utility/constants/global_variable.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/dashboard_provider.dart';

import '../../../paper_size/provider/dot_label_paper_size_provider.dart';
import '../../../paper_size/view/widgets/common_row.dart';

class DotBar {
  static PreferredSizeWidget dotAppBar({
    required BuildContext context,
    required void Function()? onPressed,
  }) =>
      AppBar(
        backgroundColor: const Color(0xffFFFFFF),
        automaticallyImplyLeading: false,
        title: Consumer<DashboardProvider>(
          builder: (context, dashProvider, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 30.w,
                  child: IconButton(
                    onPressed: onPressed,
                    icon: const Icon(Icons.arrow_back_ios),
                    color: Colors.grey,
                  ),
                ),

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
                          return AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                            backgroundColor: Colors.white,
                            title: Consumer<DotLabelPaperSizeProvider>(
                              builder: (context, dotLabel, child) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Text(AppLocalizations.of(context)!.editSize, style: Theme.of(context).textTheme.titleLarge),
                                    const SizedBox(height: DSizes.spaceBtwItems),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 40.h,
                                          child: CommonRow(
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
                                        ),
                                        const SizedBox(height: DSizes.spaceBtwItems),
                                        Text(AppLocalizations.of(context)!.width, style: Theme.of(context).textTheme.bodyLarge),
                                        Row(
                                          children: [
                                            SizedBox(
                                              width: 160.w,
                                              height: 40.h,
                                              child: TextFormField(
                                                maxLength: 3,
                                                readOnly: true,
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
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Text('mm', style: Theme.of(context).textTheme.bodyLarge),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: DSizes.spaceBtwItems),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(AppLocalizations.of(context)!.height, style: Theme.of(context).textTheme.bodyLarge),
                                        Row(
                                          children: [
                                            SizedBox(
                                              height: 40.h,
                                              width: 160.w,
                                              child: TextFormField(
                                                maxLength: 3,
                                                readOnly: true,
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
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Text('mm', style: Theme.of(context).textTheme.bodyLarge),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                            actions: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(child: CancelButton(height: DSizes.buttonHeight)),
                                  const SizedBox(width: DSizes.spaceBtwItems),
                                  Flexible(
                                    child: PrimaryButton(
                                      height: DSizes.buttonHeight,
                                      tittleText: Text(AppLocalizations.of(context)!.save),
                                      onPressed: () async {
                                        Navigator.pop(context);
                                        dashProvider.calculateLabelDimensions(
                                          context: context,
                                          paperWidth: mainPaperWidth.toInt(),
                                          paperHeight: mainPaperHeight.toInt(),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              )
                            ],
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
