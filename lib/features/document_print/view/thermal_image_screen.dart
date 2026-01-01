import 'dart:math';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../provider/thermal_image_provider.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../common_function/style/app_bar/app_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import '../../../common_function/style/button/primary_button.dart';
import '../../../data_layer/server/repository/payment/get_payment.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/document_reusable_function.dart';

class ThermalImageScreen extends StatefulWidget {
  final List<String> imagePaths;
  const ThermalImageScreen({super.key, required this.imagePaths});

  @override
  ThermalImageScreenState createState() => ThermalImageScreenState();
}

class ThermalImageScreenState extends State<ThermalImageScreen> {
  @override
  void initState() {
    context.customImageProvider.initData(widget.imagePaths);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.thermalPrinter),
        bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
          child: Consumer<ThermalImageProvider>(
            builder: (context, imageProvide, child) {
              return PrimaryButton(
                height: DSizes.buttonHeight,
                width: double.infinity,
                tittleText: Text(imageProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview),
                isLoading: imageProvide.isPrintLoading,
                onPressed: () {
                  imageProvide.isLoading ? null : imageProvide.startPrint();
                },
              );
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.all(DSizes.paddingMd),
            child: Consumer<ThermalImageProvider>(
              builder: (context, imageProvide, child) {
                return Column(
                  children: [
                    /// Image View Screen
                    Container(
                      height: 450.h,
                      padding: REdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: imageProvide.isLoading
                            ? const CircularProgressIndicator()
                            : PageView.builder(
                                itemCount: imageProvide.allPdfPage.length,
                                controller: PageController(),
                                onPageChanged: (index) {
                                  imageProvide.updateStartPage(index);
                                },
                                itemBuilder: (context, index) {
                                  return Center(
                                    child: Transform.rotate(
                                      angle: imageProvide.rotationDegree * (pi / 180),
                                      child: Image.memory(
                                        imageProvide.allPdfPage[index],
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    /// show Total Page Count Section
                    SizedBox(
                        height: 20.h,
                        child: Center(
                          child: Text(
                            '${imageProvide.startPage}/${imageProvide.totalPages} TP: ${widget.imagePaths.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )),
                    SizedBox(height: DSizes.spaceBtwItems),

                    /// Aspect Ratio and save data CheckBox
                    SizedBox(
                      height: 24.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 20.w,
                                child: Checkbox(
                                  value: imageProvide.isAspectRatio,
                                  onChanged: (newValue) {
                                    imageProvide.setIsAspectRatio();
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                AppLocalizations.of(context)!.preserveAspectRatio,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Checkbox(
                                value: imageProvide.isSaveData,
                                onChanged: (newValue) {
                                  imageProvide.setIsSaveData();
                                },
                              ),
                              Text(
                                AppLocalizations.of(context)!.saveData,
                                style: context.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    /// Crop Section
                    SizedBox(
                      height: 24.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // crop button
                          InkWell(
                            onTap: () => imageProvide.setCrop(context),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.crop,
                                  color: Colors.black,
                                  size: 26.w,
                                ),
                                SizedBox(width: 12.w),
                                Text(
                                  AppLocalizations.of(context)!.cropPdf,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),

                          // select checkbox
                          InkWell(
                            onTap: () => GetPaymentUi().paymentCropSection(
                              context: context,
                              userEmail: LocalData.userEmail,
                              setAllPageCrop: () {
                                imageProvide.setAllPageCrop();
                              },
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: imageProvide.isAllPagesCropped,
                                  onChanged: (newValue) {
                                    GetPaymentUi().paymentCropSection(
                                      context: context,
                                      userEmail: LocalData.userEmail,
                                      setAllPageCrop: () {
                                        imageProvide.setAllPageCrop();
                                      },
                                    );
                                  },
                                ),
                                Text(
                                  AppLocalizations.of(context)!.allPages,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Height
                    if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            imageProvide.paperHeightControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          imageProvide.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Width
                    if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            imageProvide.paperWidthControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          imageProvide.rotatedUserInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Width
                    if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            imageProvide.paperWidthControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          imageProvide.userInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Height
                    if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            imageProvide.paperHeightControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          imageProvide.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Paper Start
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_s.png',
                      text: AppLocalizations.of(context)!.pageStart,
                      countController: imageProvide.pageStartController,
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Paper End
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_e.png',
                      text: AppLocalizations.of(context)!.pageEnd,
                      countController: imageProvide.pageEndController,
                      onChange: (value) {
                        imageProvide.checkPaperEnd(value);
                      },
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/icons/pdf_f/rotation.png',
                              width: 24.w,
                              height: 24.h,
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              AppLocalizations.of(context)!.rotate,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => imageProvide.uiChangeRotation(context),
                          child: Container(
                            alignment: Alignment.center,
                            width: 80.w,
                            height: 30.h,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey, width: 1),
                                borderRadius: BorderRadius.all(Radius.circular(4))),
                            child: Text(
                              '${imageProvide.rotationDegree}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
