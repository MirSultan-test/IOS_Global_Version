import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../default/app_bar.dart';
import '../../../userDataModel/UserData.dart';
import '../../common/common_dot_function.dart';
import '../provider/thermal_image_provider.dart';
import '../../common/document_reusable_function.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';

class ThermalImageViewScreen extends StatefulWidget {
  final List<String> imagePaths;
  const ThermalImageViewScreen({Key? key, required this.imagePaths}) : super(key: key);

  @override
  ThermalImageViewScreenState createState() => ThermalImageViewScreenState();
}

class ThermalImageViewScreenState extends State<ThermalImageViewScreen> {
  @override
  void initState() {
    context.thermalImageProvider.initData(widget.imagePaths);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar3(AppLocalizations.of(context)!.thermalPrinter, context),
      bottomNavigationBar: Padding(
        padding: REdgeInsets.all(10),
        child: Consumer<ThermalImageProvider>(
          builder: (context, imageProvide, child) {
            return ReusableButton(
              height: 45.h,
              width: double.infinity,
              buttonColor: primaryBlue,
              text: imageProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview,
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
          padding: const EdgeInsets.all(20),
          child: Consumer<ThermalImageProvider>(
            builder: (context, imageProvide, child) {
              return Column(
                children: [
                  /// Image View Screen
                  Container(
                    height: 450,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: imageProvide.isLoading
                          ? const CircularProgressIndicator(
                              backgroundColor: Colors.white,
                              color: primaryBlue,
                              strokeWidth: 2,
                            )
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
                  const SizedBox(height: 5),

                  /// show Total Page Count Section
                  SizedBox(
                      height: 20.h,
                      child: Center(
                        child: Text('${imageProvide.startPage}/${imageProvide.totalPages} TP: ${widget.imagePaths.length}'),
                      )),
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
                                value: imageProvide.isAspectRatio,
                                onChanged: (newValue) {
                                  imageProvide.setIsAspectRatio();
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
                              value: imageProvide.isSaveData,
                              onChanged: (newValue) {
                                imageProvide.setIsSaveData();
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
                          onTap: () => imageProvide.setCrop(context),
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
                              imageProvide.setAllPageCrop();
                            },
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: imageProvide.isAllPagesCropped,
                                onChanged: (newValue) {
                                  paymentCropSection(
                                    context: context,
                                    userEmail: UserData.userEmail,
                                    setAllPageCrop: () {
                                      imageProvide.setAllPageCrop();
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
                  if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_h.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(H)',
                      countController: imageProvide.paperHeightControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (height) {
                        imageProvide.rotatedUserInputWidthHeight(selectField: 'HEIGHT', height: height);
                      },
                    ),
                  if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270) SizedBox(height: 10.h),

                  /// Rotation Paper Width
                  if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_w.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(W)',
                      countController: imageProvide.paperWidthControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (width) {
                        imageProvide.rotatedUserInputWidthHeight(selectField: 'WIDTH', width: width);
                      },
                    ),
                  if (imageProvide.rotationDegree == 90 || imageProvide.rotationDegree == 270) SizedBox(height: 10.h),

                  /// without Rotation Paper Width
                  if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_w.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(W)',
                      countController: imageProvide.paperWidthControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (width) {
                        imageProvide.userInputWidthHeight(selectField: 'WIDTH', width: width);
                      },
                    ),
                  if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270) SizedBox(height: 10.h),

                  /// without Rotation Paper Height
                  if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270)
                    DocCustomRowWidget(
                      imagePath: 'assets/icons/pdf_f/paper_h.png',
                      text: '${AppLocalizations.of(context)!.paperSize}(H)',
                      countController: imageProvide.paperHeightControllers[imageProvide.startPage - 1] ?? TextEditingController(),
                      onChange: (height) {
                        imageProvide.userInputWidthHeight(selectField: 'HEIGHT', height: height);
                      },
                    ),
                  if (imageProvide.rotationDegree != 90 && imageProvide.rotationDegree != 270) SizedBox(height: 10.h),

                  /// Input Tex field Paper Start
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_s.png',
                    text: AppLocalizations.of(context)!.pageStart,
                    countController: imageProvide.pageStartController,
                  ),
                  SizedBox(height: 10.h),

                  /// Input Tex field Paper End
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_e.png',
                    text: AppLocalizations.of(context)!.pageEnd,
                    countController: imageProvide.pageEndController,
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
                        onTap: () => imageProvide.uiChangeRotation(context),
                        child: Container(
                          alignment: Alignment.center,
                          width: 65.w,
                          height: 25.h,
                          decoration: BoxDecoration(
                              color: const Color(0xff004368).withOpacity(0.08), borderRadius: BorderRadius.circular(5)),
                          child: Padding(
                            padding: REdgeInsets.symmetric(vertical: 5),
                            child: Text(
                              '${imageProvide.rotationDegree}',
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
