import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/dot_image_provider.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/local_storage/local_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common_function/style/app_bar/app_bar.dart';
import '../../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../../../data_layer/server/repository/payment/get_payment.dart';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/select_paper_height.dart';
import 'package:com.grozziie.printer/features/document_print/view/widget/document_reusable_function.dart';

class DotImageScreen extends StatefulWidget {
  final List<String> imagePaths;
  const DotImageScreen({super.key, required this.imagePaths});

  @override
  State<DotImageScreen> createState() => _DotPdfScreenState();
}

class _DotPdfScreenState extends State<DotImageScreen> {
  @override
  void initState() {
    context.dotImageProvider.initData(filePaths: widget.imagePaths);
    // Update totalPages and aspect ratio

    context.dotImageProvider.pageStartController = TextEditingController(text: '1');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.dotMatrixPrinter),
        bottomNavigationBar: Padding(
          padding: DPaddingTheme.bottomNavigationBarPadding(context),
          child: Consumer<DotImageProvider>(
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
            child: Consumer<DotImageProvider>(
              builder: (context, dotImageProvider, child) {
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
                        child: dotImageProvider.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : PageView.builder(
                                itemCount: dotImageProvider.totalPages,
                                controller: PageController(),
                                onPageChanged: (index) {
                                  dotImageProvider.updateStartPage(index);
                                },
                                itemBuilder: (context, index) {
                                  if (index < dotImageProvider.allPdfPage.length) {
                                    return Center(
                                      child: Transform.rotate(
                                        angle: dotImageProvider.rotationDegree * (pi / 180),
                                        child: Image.memory(
                                          dotImageProvider.allPdfPage[index],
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
                              '${dotImageProvider.startPage}/${dotImageProvider.totalPages} TP: ${widget.imagePaths.length}',
                              style: Theme.of(context).textTheme.bodySmall),
                        )),
                    SizedBox(height: DSizes.spaceBtwItems),

                    /// Aspect Ratio CheckBox
                    SizedBox(
                      height: 24.h,
                      child: Row(
                        children: [
                          /// Aspect Ratio CheckBox
                          Row(
                            children: [
                              SizedBox(
                                width: 20.w,
                                child: Checkbox(
                                  value: dotImageProvider.isAspectRatio,
                                  onChanged: (newValue) {
                                    dotImageProvider.setIsAspectRatio();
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
                          SizedBox(width: DSizes.spaceBtwItems),

                          /// Default Auto Crop CheckBox
                          Row(
                            children: [
                              SizedBox(
                                width: 20.w,
                                child: Checkbox(
                                  value: dotImageProvider.isDefaultAutoCrop,
                                  onChanged: (newValue) {
                                    dotImageProvider.setDefaultAutoCrop();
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
                    SizedBox(height: DSizes.spaceBtwItems),

                    /// Crop Section
                    SizedBox(
                      height: 24.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // crop button
                          InkWell(
                            onTap: () => dotImageProvider.setCrop(context),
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
                                dotImageProvider.setAllPageCrop();
                              },
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: dotImageProvider.isAllPagesCropped,
                                  onChanged: (newValue) {
                                    GetPaymentUi().paymentCropSection(
                                      context: context,
                                      userEmail: LocalData.userEmail,
                                      setAllPageCrop: () {
                                        dotImageProvider.setAllPageCrop();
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

                    /* /// Connect Section
                    SizedBox(
                      height: 24.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          /// Connectivity tittle
                          Flexible(
                            child: Row(
                              children: [
                                /// Icon
                                Image(width: 24.w, height: 24.h, image: const AssetImage('assets/icons/pdf_f/Printer.png')),
                                SizedBox(width: 10.w),

                                /// Connection Text
                                Text(AppLocalizations.of(context)!.connectingVia, style: Theme.of(context).textTheme.bodyLarge),
                              ],
                            ),
                          ),

                          /// Connectivity Type
                          Flexible(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Wifi Part
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 28.w,
                                      child: Radio(
                                        activeColor: DColors.primary,
                                        value: ConnectionType.wifi,
                                        groupValue: dotImageProvider.connectionType,
                                        onChanged: (value) {
                                          dotImageProvider.updateConnectionType(ConnectionType.wifi);
                                        },
                                      ),
                                    ),
                                    Text(AppLocalizations.of(context)!.wiFi, style: Theme.of(context).textTheme.bodyLarge),
                                  ],
                                ),

                                // Bluetooth part
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 28.w,
                                      child: Radio(
                                        activeColor: DColors.primary,
                                        value: ConnectionType.bluetooth,
                                        groupValue: dotImageProvider.connectionType,
                                        onChanged: (value) {
                                          dotImageProvider.updateConnectionType(ConnectionType.bluetooth);
                                        },
                                      ),
                                    ),
                                    Text(AppLocalizations.of(context)!.bluetooth, style: Theme.of(context).textTheme.bodyLarge),
                                  ],
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),*/

                    /// Select Paper Size height
                    SelectedPaperHeight<DotImageProvider>(
                      context: context,
                      provider: dotImageProvider,
                      showPickerDialog: (ctx) => dotImageProvider.showPickerDialog(ctx),
                      selectedPaperHeight: dotImageProvider.selectedPaperHeight,
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Height
                    if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            dotImageProvider.paperHeightControllers[dotImageProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          dotImageProvider.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Rotation Paper Width
                    if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            dotImageProvider.paperWidthControllers[dotImageProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          dotImageProvider.rotatedUserInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Width
                    if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_w.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(W)',
                        countController:
                            dotImageProvider.paperWidthControllers[dotImageProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (width) {
                          dotImageProvider.userInputWidthHeight(selectField: 'WIDTH', width: width);
                        },
                      ),
                    if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// without Rotation Paper Height
                    if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270)
                      DocCustomRowWidget(
                        imagePath: 'assets/icons/pdf_f/paper_h.png',
                        text: '${AppLocalizations.of(context)!.paperSize}(H)',
                        countController:
                            dotImageProvider.paperHeightControllers[dotImageProvider.startPage - 1] ?? TextEditingController(),
                        onChange: (height) {
                          dotImageProvider.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                        },
                      ),
                    if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270)
                      SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Paper Start
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_s.png',
                      text: AppLocalizations.of(context)!.pageStart,
                      countController: dotImageProvider.pageStartController,
                    ),
                    SizedBox(height: DSizes.spaceBtwItems.h),

                    /// Input Tex field Paper End
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_e.png',
                      text: AppLocalizations.of(context)!.pageEnd,
                      countController: dotImageProvider.pageEndController,
                      onChange: (value) {
                        dotImageProvider.checkPaperEnd(value);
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
                          onTap: () => dotImageProvider.uiChangeRotation(context),
                          child: Container(
                            alignment: Alignment.center,
                            width: 80.w,
                            height: 30.h,
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey, width: 1),
                                borderRadius: BorderRadius.all(Radius.circular(4))),
                            child: Text(
                              '${dotImageProvider.rotationDegree}',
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
