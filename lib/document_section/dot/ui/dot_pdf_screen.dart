import 'dart:math';
import 'package:flutter/material.dart';
import '../../../default/app_bar.dart';
import 'package:provider/provider.dart';
import '../../../userDataModel/UserData.dart';
import '../provider/dot_pdf_provider.dart';
import '../../common/common_dot_function.dart';
import '../../common/document_reusable_function.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/app_style.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/utility/extension.dart';

class DotPdfScreen extends StatefulWidget {
  final List<String> pdfPaths;
  const DotPdfScreen({Key? key, required this.pdfPaths}) : super(key: key);

  @override
  State<DotPdfScreen> createState() => _DotPdfScreenState();
}

class _DotPdfScreenState extends State<DotPdfScreen> {
  @override
  void initState() {
    context.dotPdfProvider.initData(filePaths: widget.pdfPaths);
    context.dotPdfProvider.pageStartController = TextEditingController(text: '1');
    context.dotPdfProvider.scaleController = TextEditingController(text: '4');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar3(AppLocalizations.of(context)!.dotMatrixPrinter, context),
      bottomNavigationBar: Padding(
        padding: REdgeInsets.all(10),
        child: Consumer<DotPdfProvider>(
          builder: (context, dotPdfProvide, child) {
            return ReusableButton(
              height: 45.h,
              width: double.infinity,
              buttonColor: primaryBlue,
              text: dotPdfProvide.isLoading ? '' : AppLocalizations.of(context)!.printPreview,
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
          padding: const EdgeInsets.all(20),
          child: Consumer<DotPdfProvider>(
            builder: (context, dotPdfProvider, child) {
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
                      child: dotPdfProvider.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                backgroundColor: Colors.white,
                                color: primaryBlue,
                                strokeWidth: 2,
                              ),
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
                                    child: CircularProgressIndicator(
                                      backgroundColor: Colors.white,
                                      color: primaryBlue,
                                      strokeWidth: 2,
                                    ),
                                  );
                                }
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
                            'Pages: ${dotPdfProvider.startPage}/${dotPdfProvider.totalPages} Pdf: ${dotPdfProvider.currentPdfIndex}/${widget.pdfPaths.length}'),
                      )),
                  const SizedBox(height: 10),

                  /// Aspect Ratio CheckBox
                  Container(
                    height: 25.h,
                    padding: REdgeInsets.only(left: 5),
                    child: InkWell(
                      onTap: () => dotPdfProvider.setIsAspectRatio(),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            padding: const EdgeInsets.only(left: 12),
                            child: Checkbox(
                              value: dotPdfProvider.isAspectRatio,
                              onChanged: (newValue) {
                                dotPdfProvider.setIsAspectRatio();
                              },
                              activeColor: primaryBlue,
                              checkColor: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 23),
                          Text(
                            AppLocalizations.of(context)!.preserveAspectRatio,
                            style: TextStyle(fontSize: 15.sp),
                          ),
                        ],
                      ),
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
                          onTap: () => dotPdfProvider.setCrop(context),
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
                              dotPdfProvider.setAllPageCrop();
                            },
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: dotPdfProvider.isAllPagesCropped,
                                onChanged: (newValue) {
                                  paymentCropSection(
                                    context: context,
                                    userEmail: UserData.userEmail,
                                    setAllPageCrop: () {
                                      dotPdfProvider.setAllPageCrop();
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

                  /// Connect Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// Connectivity tittle
                      Expanded(
                        child: Row(
                          children: [
                            /// Icon
                            Image(width: 24.w, height: 24.h, image: const AssetImage('assets/icons/pdf_f/Printer.png')),
                            SizedBox(width: 10.w),

                            /// Connection Text
                            Text(AppLocalizations.of(context)!.connectingVia,
                                overflow: TextOverflow.ellipsis, softWrap: true, style: TextStyle(fontSize: 15.sp)),
                          ],
                        ),
                      ),

                      /// Connectivity Type
                      SizedBox(
                        width: 180.w,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Wifi Part
                            Row(
                              children: [
                                SizedBox(
                                  width: 40.w,
                                  child: Radio(
                                    activeColor: primaryBlue,
                                    value: ConnectionType.wifi,
                                    groupValue: dotPdfProvider.connectionType,
                                    onChanged: (value) {
                                      dotPdfProvider.updateConnectionType(ConnectionType.wifi);
                                    },
                                  ),
                                ),
                                Text(AppLocalizations.of(context)!.wiFi, style: TextStyle(fontSize: 15.sp)),
                              ],
                            ),

                           /* // Bluetooth part
                            Row(
                              children: [
                                SizedBox(
                                  width: 40.w,
                                  child: Radio(
                                    activeColor: primaryBlue,
                                    value: ConnectionType.bluetooth,
                                    groupValue: dotPdfProvider.connectionType,
                                    onChanged: (value) {
                                      dotPdfProvider.updateConnectionType(ConnectionType.bluetooth);
                                    },
                                  ),
                                ),
                                Text(AppLocalizations.of(context)!.bluetooth, style: TextStyle(fontSize: 15.sp)),
                              ],
                            ),*/
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 10.h),

                  /// Select Paper Size height
                  SelectedPaperHeight<DotPdfProvider>(
                    context: context,
                    provider: dotPdfProvider,
                    showPickerDialog: (ctx) => dotPdfProvider.showPickerDialog(ctx),
                    selectedPaperHeight: dotPdfProvider.selectedPaperHeight,
                  ),
                  SizedBox(height: 10.h),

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
                  if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (dotPdfProvider.rotationDegree == 90 || dotPdfProvider.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270) SizedBox(height: 10.h),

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
                  if (dotPdfProvider.rotationDegree != 90 && dotPdfProvider.rotationDegree != 270) SizedBox(height: 10.h),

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
                  ),
                  SizedBox(height: 10.h),

                  /// Input Tex field Scale
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_e.png',
                    text: AppLocalizations.of(context)!.scale,
                    countController: dotPdfProvider.scaleController,
                    onChange: (scale) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        dotPdfProvider.setPaperScale(context, widget.pdfPaths, scale);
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
                        onTap: () => dotPdfProvider.uiChangeRotation(context),
                        child: Container(
                          alignment: Alignment.center,
                          width: 65.w,
                          height: 25.h,
                          decoration: BoxDecoration(
                              color: const Color(0xff004368).withOpacity(0.08), borderRadius: BorderRadius.circular(5)),
                          child: Padding(
                            padding: REdgeInsets.symmetric(vertical: 2),
                            child: Text('${dotPdfProvider.rotationDegree}', style: TextStyle(fontSize: 15.sp)),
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
