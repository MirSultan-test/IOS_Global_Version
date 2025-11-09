import 'dart:math';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/document_reusable_function.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/select_paper_height.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data_layer/server/repository/payment/get_payment.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/enum/app_enum.dart';
import '../../../utility/local_storage/local_data.dart';
import '../provider/dot_document_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';

class DotDocumentScreen extends StatefulWidget {
  final List<String> documentPaths;
  const DotDocumentScreen({super.key, required this.documentPaths});

  @override
  State<DotDocumentScreen> createState() => _DotDocumentScreenState();
}

class _DotDocumentScreenState extends State<DotDocumentScreen> {
  @override
  void initState() {
    context.dotPdfProvider.initData(filePaths: widget.documentPaths);
    context.dotPdfProvider.pageStartController = TextEditingController(text: '1');
    context.dotPdfProvider.scaleController = TextEditingController(text: '4');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.dotMatrixPrinter),
        bottomNavigationBar: Padding(
          padding: REdgeInsets.all(DSizes.paddingMd),
          child: Consumer<DotDocumentProvider>(
            builder: (context, dotPdfProvide, child) {
              return PrimaryButton(
                height: DSizes.buttonHeight,
                tittleText: Text(dotPdfProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview),
                isLoading: dotPdfProvide.isPrintLoading,
                onPressed: () {
                  dotPdfProvide.isLoading ? null : dotPdfProvide.startPrint();
                },
              );
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: REdgeInsets.all(DSizes.paddingMd),
            child: Consumer<DotDocumentProvider>(
              builder: (context, dotPdfProvider, child) {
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
                        child: dotPdfProvider.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : PageView.builder(
                                itemCount: dotPdfProvider.totalPages,
                                controller: PageController(),
                                onPageChanged: (index) {
                                  dotPdfProvider.updateStartPage(index);
                                },
                                itemBuilder: (context, index) {
                                  if (index < dotPdfProvider.allPdfPage.length) {
                                    return Center(
                                      child: Transform.rotate(
                                        angle: dotPdfProvider.rotationDegree * (pi / 180),
                                        child: Image.memory(
                                          dotPdfProvider.allPdfPage[index],
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    );
                                  } else {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }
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
                            'Pages: ${dotPdfProvider.startPage}/${dotPdfProvider.totalPages} Pdf: ${dotPdfProvider.currentPdfIndex}/${widget.documentPaths.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )),
                    SizedBox(height: DSizes.spaceBtwItems),

                    /// Aspect Ratio CheckBox
                    Container(
                      height: 24.h,
                      padding: REdgeInsets.only(left: 5),
                      child: Row(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 20.w,
                                child: Checkbox(
                                  value: dotPdfProvider.isAspectRatio,
                                  onChanged: (newValue) {
                                    dotPdfProvider.setIsAspectRatio();
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                AppLocalizations.of(context)!.preserveAspectRatio,
                                style: context.bodySmall,
                              ),
                            ],
                          ),
                          SizedBox(width: DSizes.spaceBtwItems),
                          Row(
                            children: [
                              SizedBox(
                                width: 20.w,
                                child: Checkbox(
                                  value: dotPdfProvider.isDefaultAutoCrop,
                                  onChanged: (newValue) {
                                    dotPdfProvider.setDefaultAutoCrop();
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                AppLocalizations.of(context)!.allCropPage,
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
                            onTap: () => dotPdfProvider.setCrop(context),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.crop,
                                  color: Colors.black,
                                  size: 26.w,
                                ),
                                SizedBox(width: 10.w),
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
                                dotPdfProvider.setAllPageCrop();
                              },
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: dotPdfProvider.isAllPagesCropped,
                                  onChanged: (newValue) {
                                    GetPaymentUi().paymentCropSection(
                                      context: context,
                                      userEmail: LocalData.userEmail,
                                      setAllPageCrop: () {
                                        dotPdfProvider.setAllPageCrop();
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

                    /// Select Paper Size height
                    SelectedPaperHeight<DotDocumentProvider>(
                      context: context,
                      provider: dotPdfProvider,
                      showPickerDialog: (ctx) => dotPdfProvider.showPickerDialog(ctx),
                      selectedPaperHeight: dotPdfProvider.selectedPaperHeight,
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Height
                    if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            dotPdfProvider.paperHeightControllers[dotPdfProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          dotPdfProvider.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Width
                    if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            dotPdfProvider.paperWidthControllers[dotPdfProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          dotPdfProvider.rotatedUserInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Width
                    if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            dotPdfProvider.paperWidthControllers[dotPdfProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          dotPdfProvider.userInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Height
                    if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            dotPdfProvider.paperHeightControllers[dotPdfProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          dotPdfProvider.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Paper Start
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_s.png',
                      text: AppLocalizations.of(context)!.pageStart,
                      countController: dotPdfProvider.pageStartController,
                    ),
                    SizedBox(height: 10.h),

                    /// Input Tex field Paper End
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_e.png',
                      text: AppLocalizations.of(context)!.pageEnd,
                      countController: dotPdfProvider.pageEndController,
                      onChange: (value) {
                        dotPdfProvider.checkPaperEnd(value);
                      },
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Scale
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_e.png',
                      text: AppLocalizations.of(context)!.scale,
                      countController: dotPdfProvider.scaleController,
                      onChange: (scale) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          dotPdfProvider.setPaperScale(context, widget.documentPaths, scale);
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
                          onTap: () => dotPdfProvider.uiChangeRotation(context),
                          child: Container(
                            alignment: Alignment.center,
                            width: 80.w,
                            height: 30.h,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey, width: 1),
                                borderRadius: BorderRadius.all(Radius.circular(4))),
                            child: Text(
                              '${dotPdfProvider.rotationDegree}',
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
