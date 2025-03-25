import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../default/app_bar.dart';
import '../../../userDataModel/UserData.dart';
import '../../common/common_dot_function.dart';
import '../../common/document_reusable_function.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/document_section/thermal/provider/thermal_pdf_provider.dart';

class ThermalPdfScreen extends StatefulWidget {
  final List<String> pdfPaths;
  ThermalPdfScreen({super.key, required dynamic pdfPaths}) : pdfPaths = pdfPaths is String ? [pdfPaths] : pdfPaths;

  @override
  ThermalPdfScreenState createState() => ThermalPdfScreenState();
}

class ThermalPdfScreenState extends State<ThermalPdfScreen> {
  @override
  void initState() {
    context.thermalPdfProvider.initData(filePaths: widget.pdfPaths);
    context.thermalPdfProvider.pageStartController = TextEditingController(text: '1');
    context.thermalPdfProvider.scaleController = TextEditingController(text: '2');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar3(AppLocalizations.of(context)!.thermalPrinter, context),
      bottomNavigationBar: Padding(
        padding: REdgeInsets.all(10),
        child: Consumer<ThermalPdfProvider>(
          builder: (context, thermalPdfProvide, child) {
            return ReusableButton(
              height: 45.h,
              width: double.infinity,
              buttonColor: primaryBlue,
              text: thermalPdfProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview,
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
          padding: const EdgeInsets.all(20),
          child: Consumer<ThermalPdfProvider>(
            builder: (context, thermalPdfProvide, child) {
              return Column(
                children: [
                  /// Pdf View Screen
                  Container(
                    height: 450,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: thermalPdfProvide.isLoading
                          ? const CircularProgressIndicator(
                              backgroundColor: Colors.white,
                              color: primaryBlue,
                              strokeWidth: 2,
                            )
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
                                    child: Image.memory(
                                      thermalPdfProvide.allPdfPage[index],
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 5),

                  /// show Total Page Count Section
                  SizedBox(
                    height: 20.h,
                    child: Center(
                      child: Text(
                          'Pages: ${thermalPdfProvide.startPage}/${thermalPdfProvide.totalPages} Pdf: ${thermalPdfProvide.currentPdfIndex}/${widget.pdfPaths.length} '),
                    ),
                  ),
                  const SizedBox(height: 10),

                  /// Aspect Ratio and save data CheckBox
                  SizedBox(
                    height: 25.h,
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
                                activeColor: primaryBlue,
                                checkColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              AppLocalizations.of(context)!.preserveAspectRatio,
                              style: TextStyle(fontSize: 12.sp),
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
                              activeColor: primaryBlue,
                              checkColor: Colors.white,
                            ),
                            Text(
                              AppLocalizations.of(context)!.saveData,
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  /// Crop Section
                  SizedBox(
                    height: 20.h,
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
                                size: 24.w,
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                AppLocalizations.of(context)!.cropPdf,
                                style: TextStyle(fontSize: 15.sp),
                              ),
                            ],
                          ),
                        ),

                        // select checkbox
                        InkWell(
                          onTap: () => paymentCropSection(
                            context: context,
                            userEmail: UserData.userEmail,
                            setAllPageCrop: () {
                              thermalPdfProvide.setAllPageCrop();
                            },
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: thermalPdfProvide.isAllPagesCropped,
                                onChanged: (newValue) {
                                  paymentCropSection(
                                    context: context,
                                    userEmail: UserData.userEmail,
                                    setAllPageCrop: () {
                                      thermalPdfProvide.setAllPageCrop();
                                    },
                                  );
                                },
                                activeColor: primaryBlue,
                                checkColor: Colors.white,
                              ),
                              Text(
                                'All Page',
                                style: TextStyle(fontSize: 15.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),

                  /// Rotation Paper Height
                  if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_h.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(H)',
                      countController:
                          thermalPdfProvide.paperHeightControllers[thermalPdfProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (height) {
                        thermalPdfProvide.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                      },
                    ),
                  if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (thermalPdfProvide.rotationDegree == 90 || thermalPdfProvide.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270) SizedBox(height: 10.h),

                  /// without Rotation Paper Height
                  if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_h.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(H)',
                      countController:
                          thermalPdfProvide.paperHeightControllers[thermalPdfProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (height) {
                        thermalPdfProvide.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                      },
                    ),
                  if (thermalPdfProvide.rotationDegree != 90 && thermalPdfProvide.rotationDegree != 270) SizedBox(height: 10.h),

                  /// Input Tex field Paper Start
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_s.png',
                    text: AppLocalizations.of(context)!.pageStart,
                    countController: thermalPdfProvide.pageStartController,
                  ),
                  SizedBox(height: 10.h),

                  /// Input Tex field Paper End
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_e.png',
                    text: AppLocalizations.of(context)!.pageEnd,
                    countController: thermalPdfProvide.pageEndController,
                  ),
                  SizedBox(height: 10.h),

                  /// Input Tex field Scale
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_e.png',
                    text: AppLocalizations.of(context)!.scale,
                    countController: thermalPdfProvide.scaleController,
                    onChange: (scale) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        thermalPdfProvide.setPaperScale(context, widget.pdfPaths, scale);
                      });
                    },
                  ),
                  SizedBox(height: 10.h),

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
                          SizedBox(width: 10.w),
                          Text(AppLocalizations.of(context)!.rotate, style: TextStyle(fontSize: 15.sp)),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => thermalPdfProvide.uiChangeRotation(context),
                        child: Container(
                          alignment: Alignment.center,
                          width: 65.w,
                          height: 25.h,
                          decoration: BoxDecoration(
                              color: const Color(0xff004368).withOpacity(0.08), borderRadius: BorderRadius.circular(5)),
                          child: Padding(
                            padding: REdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              '${thermalPdfProvide.rotationDegree}',
                              style: TextStyle(fontSize: 15.sp),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
