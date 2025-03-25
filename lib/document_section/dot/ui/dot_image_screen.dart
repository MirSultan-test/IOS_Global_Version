import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../default/app_bar.dart';
import '../../../userDataModel/UserData.dart';
import '../../../utility/app_style.dart';
import '../../common/common_dot_function.dart';
import '../provider/dot_image_provider.dart';
import '../../common/document_reusable_function.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DotImageScreen extends StatefulWidget {
  final List<String> imagePaths;
  const DotImageScreen({Key? key, required this.imagePaths}) : super(key: key);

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
    return Scaffold(
      appBar: appBar3(AppLocalizations.of(context)!.dotMatrixPrinter, context),
      bottomNavigationBar: Padding(
        padding: REdgeInsets.all(10),
        child: Consumer<DotImageProvider>(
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
          child: Consumer<DotImageProvider>(
            builder: (context, dotImageProvider, child) {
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
                      child: dotImageProvider.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                backgroundColor: Colors.white,
                                color: primaryBlue,
                                strokeWidth: 2,
                              ),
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
                        child:
                            Text('${dotImageProvider.startPage}/${dotImageProvider.totalPages} TP: ${widget.imagePaths.length}'),
                      )),
                  const SizedBox(height: 10),

                  /// Aspect Ratio CheckBox
                  Container(
                    height: 25.h,
                    padding: REdgeInsets.only(left: 5),
                    child: InkWell(
                      onTap: () => dotImageProvider.setIsAspectRatio(),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            padding: const EdgeInsets.only(left: 12),
                            child: Checkbox(
                              value: dotImageProvider.isAspectRatio,
                              onChanged: (newValue) {
                                dotImageProvider.setIsAspectRatio();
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
                          onTap: () => dotImageProvider.setCrop(context),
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
                              dotImageProvider.setAllPageCrop();
                            },
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: dotImageProvider.isAllPagesCropped,
                                onChanged: (newValue) {
                                  paymentCropSection(
                                    context: context,
                                    userEmail: UserData.userEmail,
                                    setAllPageCrop: () {
                                      dotImageProvider.setAllPageCrop();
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
                                    groupValue: dotImageProvider.connectionType,
                                    onChanged: (value) {
                                      dotImageProvider.updateConnectionType(ConnectionType.wifi);
                                    },
                                  ),
                                ),
                                Text(AppLocalizations.of(context)!.wiFi, style: TextStyle(fontSize: 15.sp)),
                              ],
                            ),

                            /*// Bluetooth part
                            Row(
                              children: [
                                SizedBox(
                                  width: 40.w,
                                  child: Radio(
                                    activeColor: primaryBlue,
                                    value: ConnectionType.bluetooth,
                                    groupValue: dotImageProvider.connectionType,
                                    onChanged: (value) {
                                      dotImageProvider.updateConnectionType(ConnectionType.bluetooth);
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
                  SelectedPaperHeight<DotImageProvider>(
                    context: context,
                    provider: dotImageProvider,
                    showPickerDialog: (ctx) => dotImageProvider.showPickerDialog(ctx),
                    selectedPaperHeight: dotImageProvider.selectedPaperHeight,
                  ),
                  SizedBox(height: 10.h),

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
                  if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (dotImageProvider.rotationDegree == 90 || dotImageProvider.rotationDegree == 270) SizedBox(height: 10.h),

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
                  if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270) SizedBox(height: 10.h),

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
                  if (dotImageProvider.rotationDegree != 90 && dotImageProvider.rotationDegree != 270) SizedBox(height: 10.h),

                  /// Input Tex field Paper Start
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_s.png',
                    text: AppLocalizations.of(context)!.pageStart,
                    countController: dotImageProvider.pageStartController,
                  ),
                  SizedBox(height: 10.h),

                  /// Input Tex field Paper End
                  DocCustomRowWidget(
                    imagePath: 'assets/icons/pdf_f/paper_e.png',
                    text: AppLocalizations.of(context)!.pageEnd,
                    countController: dotImageProvider.pageEndController,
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
                        onTap: () => dotImageProvider.uiChangeRotation(context),
                        child: Container(
                          alignment: Alignment.center,
                          width: 65.w,
                          height: 25.h,
                          decoration: BoxDecoration(
                              color: const Color(0xff004368).withOpacity(0.08), borderRadius: BorderRadius.circular(5)),
                          child: Padding(
                            padding: REdgeInsets.symmetric(vertical: 2),
                            child: Text('${dotImageProvider.rotationDegree}', style: TextStyle(fontSize: 15.sp)),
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
