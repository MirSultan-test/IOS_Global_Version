import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../route/route_name.dart';
import '../provider/thermal_document_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common_function/style/app_bar/app_bar.dart';
import '../../../common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import '../../../data_layer/server/repository/payment/get_payment.dart';
import '../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/document_reusable_function.dart';

class ThermalDocumentScreen extends StatelessWidget {
  final List<String> documentPaths;
  ThermalDocumentScreen({super.key, required dynamic documentPaths})
      : documentPaths = documentPaths is String ? [documentPaths] : documentPaths;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ThermalDocumentProvider(filePaths: documentPaths),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.thermalPrinter,
              onPress: () => Navigator.pushReplacementNamed(context, RouteNames.mainScreen)),
          bottomNavigationBar: Padding(
            padding: DPaddingTheme.bottomNavigationBarPadding(context),
            child: Consumer<ThermalDocumentProvider>(
              builder: (context, thermalPdfProvide, child) {
                return PrimaryButton(
                  height: DSizes.buttonHeight,
                  tittleText: Text(thermalPdfProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview),
                  isLoading: thermalPdfProvide.isPrintLoading,
                  onPressed: () {
                    thermalPdfProvide.isLoading ? null : thermalPdfProvide.startPrint();
                  },
                );
              },
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: REdgeInsets.all(DSizes.paddingMd),
              child: Consumer<ThermalDocumentProvider>(
                builder: (context, thermalPdfProvide, child) {
                  return Column(
                    children: [
                      /// Pdf View Screen
                      Container(
                        height: 450.h,
                        padding: REdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: thermalPdfProvide.isLoading
                              ? const CircularProgressIndicator()
                              : PageView.builder(
                                  itemCount: thermalPdfProvide.allPdfPage.length,
                                  controller: PageController(),
                                  onPageChanged: (index) {
                                    thermalPdfProvide.updateStartPage(index);
                                  },
                                  itemBuilder: (context, index) {
                                    return Center(
                                      child: Transform.rotate(
                                        angle: thermalPdfProvide.rotationDegree * (pi / 180),
                                        child: Image.memory(thermalPdfProvide.allPdfPage[index]),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                      SizedBox(height: 4.h),

                      /// show Total Page Count Section
                      SizedBox(
                        height: 20.h,
                        child: Center(
                          child: Text(
                            'Pages: ${thermalPdfProvide.startPage}/${thermalPdfProvide.totalPages} Pdf: ${thermalPdfProvide.currentPdfIndex}/${documentPaths.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ),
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
                                    value: thermalPdfProvide.isAspectRatio,
                                    onChanged: (newValue) {
                                      thermalPdfProvide.setIsAspectRatio();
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
                                  value: thermalPdfProvide.isSaveData,
                                  onChanged: (newValue) {
                                    thermalPdfProvide.setIsSaveData();
                                  },
                                ),
                                Text(
                                  AppLocalizations.of(context)!.saveData,
                                  style: Theme.of(context).textTheme.bodySmall,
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
                              onTap: () => thermalPdfProvide.setCrop(context),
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
                                  thermalPdfProvide.setAllPageCrop();
                                },
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Checkbox(
                                    value: thermalPdfProvide.isAllPagesCropped,
                                    onChanged: (newValue) {
                                      GetPaymentUi().paymentCropSection(
                                        context: context,
                                        userEmail: LocalData.userEmail,
                                        setAllPageCrop: () {
                                          thermalPdfProvide.setAllPageCrop();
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
                      if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270)
                        DocCustomRowWidget(
                          imagePath: 'assets/icons/pdf_f/paper_h.png',
                          text: '${AppLocalizations.of(context)!.paperSize}(H)',
                          countController: thermalPdfProvide.paperHeightControllers[thermalPdfProvide.startPage - 1] ??
                              TextEditingController(),
                          onChange: (height) {
                            thermalPdfProvide.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                          },
                        ),
                      if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270)
                        SizedBox(height: DSizes.spaceBtwItems.h),

                      /// Rotation Paper Width
                      if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270)
                        DocCustomRowWidget(
                          imagePath: 'assets/icons/pdf_f/paper_w.png',
                          text: '${AppLocalizations.of(context)!.paperSize}(W)',
                          countController:
                              thermalPdfProvide.paperWidthControllers[thermalPdfProvide.startPage - 1] ?? TextEditingController(),
                          onChange: (width) {
                            thermalPdfProvide.rotatedUserInputWidthHeight(selectField: 'WIDTH', width: width);
                          },
                        ),
                      if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270)
                        SizedBox(height: DSizes.spaceBtwItems.h),

                      /// without Rotation Paper Width
                      if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270)
                        DocCustomRowWidget(
                          imagePath: 'assets/icons/pdf_f/paper_w.png',
                          text: '${AppLocalizations.of(context)!.paperSize}(W)',
                          countController:
                              thermalPdfProvide.paperWidthControllers[thermalPdfProvide.startPage - 1] ?? TextEditingController(),
                          onChange: (width) {
                            thermalPdfProvide.userInputWidthHeight(selectField: 'WIDTH', width: width);
                          },
                        ),
                      if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270)
                        SizedBox(height: DSizes.spaceBtwItems.h),

                      /// without Rotation Paper Height
                      if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270)
                        DocCustomRowWidget(
                          imagePath: 'assets/icons/pdf_f/paper_h.png',
                          text: '${AppLocalizations.of(context)!.paperSize}(H)',
                          countController: thermalPdfProvide.paperHeightControllers[thermalPdfProvide.startPage - 1] ??
                              TextEditingController(),
                          onChange: (height) {
                            thermalPdfProvide.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                          },
                        ),
                      if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270)
                        SizedBox(height: DSizes.spaceBtwItems.h),

                      /// Input Tex field Paper Start
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_s.png',
                        text: AppLocalizations.of(context)!.pageStart,
                        countController: thermalPdfProvide.pageStartController,
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),

                      /// Input Tex field Paper End
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_e.png',
                        text: AppLocalizations.of(context)!.pageEnd,
                        countController: thermalPdfProvide.pageEndController,
                        onChange: (value) {
                          thermalPdfProvide.checkPaperEnd(value);
                        },
                      ),
                      SizedBox(height: DSizes.spaceBtwItems.h),

                      /// Input Tex field Scale
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_e.png',
                        text: AppLocalizations.of(context)!.scale,
                        countController: thermalPdfProvide.scaleController,
                        onChange: (scale) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            thermalPdfProvide.setPaperScale(context, documentPaths, scale);
                          });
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
                              Text(AppLocalizations.of(context)!.rotate, style: Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => thermalPdfProvide.uiChangeRotation(context),
                            child: Container(
                              alignment: Alignment.center,
                              width: 80.w,
                              height: 30.h,
                              decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey, width: 1),
                                  borderRadius: BorderRadius.all(Radius.circular(4))),
                              child: Text(
                                '${thermalPdfProvide.rotationDegree}',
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
      ),
    );
  }
}
