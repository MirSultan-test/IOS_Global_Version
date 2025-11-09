// import 'dart:async';
// import 'dart:math';
//
// import 'package:com.grozziie.printer/attendance_machine/setting.dart';
// import 'package:flutter/foundation.dart';
//
// import 'package:intl/intl.dart';
// import 'package:flutter/material.dart';
//
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import 'package:com.grozziie.printer/userDataModel/UserData.dart';
//
// import '../../../utility/app_style.dart';
//
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:flutter_image_compress/flutter_image_compress.dart';
//
// import '../../created_label_widgets/TextEditingContainer.dart';
// import '../../created_label_widgets/custome_slider.dart';
//
// import '../../created_label_widgets/table_editing_container.dart';
// import '../../created_label_widgets/variable.dart';
//
// double getLabelWidth = 50;
// double getLabelHeight = 50;
//
// int sdkPaperSizeWidth = 30;
// int sdkPaperSizeHeight = 40;
//
// double nowLabelWidth = 0;
//
// class CreatedContainerMain2 extends StatefulWidget {
//   final int? mainContainerId;
//   final String? selectPlatform;
//   final int? getContainerWidth;
//   final int? getContainerHeight;
//
//   const CreatedContainerMain2({
//     super.key,
//     this.mainContainerId,
//     this.selectPlatform,
//     this.getContainerWidth,
//     this.getContainerHeight,
//   });
//
//   @override
//   CreatedContainerMain2State createState() => CreatedContainerMain2State();
// }
//
// class CreatedContainerMain2State extends State<CreatedContainerMain2> {
//   GlobalKey globalKey = GlobalKey();
//
//   Uint8List? imageData;
//
//   String value = "";
//   bool showStyleContainer = false;
//
//   List<String> selectedItems = []; // List to store selected items
//   final Map<String, bool> selectedOptions = {
//     "Name": false,
//     "Designation": false,
//     "Department": false,
//     "Location": false,
//     "Email": false,
//     "Phone Number": false,
//   };
//   final TextEditingController _titleController = TextEditingController();
//
//   void _getHeightWidth(int paperSizeWidth, int paperSizeHeight, double limitationX) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//     final screenHeightHalf = (screenHeight - screenHeight * 0.2) / 2;
//     int screenWidthInt = screenWidth.floor();
//     sdkPaperSizeWidth = paperSizeWidth;
//     sdkPaperSizeHeight = paperSizeHeight;
//     nowLabelWidth = screenWidthInt - 10;
//     double limitation = limitationX;
//     double nowLabelHeight = 100;
//     double zoomX = paperSizeWidth / paperSizeHeight;
//     nowLabelHeight = (nowLabelWidth / zoomX);
//     if (nowLabelHeight > limitation * nowLabelWidth) {
//       nowLabelHeight = (limitation * nowLabelWidth);
//       nowLabelWidth = (nowLabelHeight * zoomX);
//     }
//     if (nowLabelHeight > screenHeightHalf) {
//       nowLabelHeight = screenHeightHalf;
//       nowLabelWidth = nowLabelHeight * zoomX;
//     }
//     getLabelWidth = nowLabelWidth;
//     getLabelHeight = nowLabelHeight;
//   }
//
//   // @override
//   // void initState() {
//   //   options.forEach((option) {
//   //     selectedOptions[option] = false;
//   //   });
//   //   super.initState();
//   // }
//
//   void _addCustomTitle() {
//     String customTitle = _titleController.text.trim();
//     if (customTitle.isNotEmpty && !selectedOptions.containsKey(customTitle)) {
//       setState(() {
//         selectedOptions[customTitle] = false; // Add new title as unselected
//       });
//       _titleController.clear();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     double screenWidth = ScreenUtil().screenWidth;
//
//     _getHeightWidth(120, 78, 1);
//
//     return WillPopScope(
//       onWillPop: () async {
//         return backButton();
//       },
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         backgroundColor: const Color(0xffFFFFFF),
//         appBar: _buildAppBar(context),
//         body: Column(
//           children: [
//             SizedBox(
//               height: MediaQuery.of(context).size.height * 0.45,
//               child: Stack(
//                 children: [
//                   Container(
//                     color: Colors.grey.shade200,
//                   ),
//                   Positioned(
//                     child: Center(child: _createdLabelContainer(getLabelWidth, getLabelHeight, context)),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(child: _chooseContainer(screenWidth, context))
//           ],
//         ),
//         bottomNavigationBar: buildBottomAppBarButton(screenWidth),
//       ),
//     );
//   }
//
//   Widget _chooseContainer(double screenWidth, BuildContext context) {
//     if (showTextEditingContainerFlag) {
//       return _showTextEditingContainer(screenWidth);
//     } else if (showTableContainerFlag) {
//       return _showTableContainer(screenWidth);
//     } else if (showKeywordContainerFlag) {
//       return _showKeywordContainer(screenWidth);
//     } else {
//       return _buildOptionsContainer(context, screenWidth);
//     }
//   }
//
//   /// Show Keyword container
//   Widget _showKeywordContainer(double screenWidth) {
//     return Stack(
//       children: [
//         Container(
//           padding: REdgeInsets.only(bottom: 30.h),
//           margin: REdgeInsets.only(top: 10.h),
//           alignment: Alignment.topCenter,
//           child: Image.asset('assets/icons/rectangle.png'),
//         ),
//         Container(
//           margin: REdgeInsets.only(top: 15.h),
//           width: screenWidth,
//           decoration: BoxDecoration(
//             color: const Color(0xff5DBCFF).withOpacity(0.13),
//             borderRadius: BorderRadius.all(Radius.circular(13.w)),
//           ),
//           child: Column(
//             children: [
//               _buildOptionRow(
//                 [
//                   _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
//                     setState(() {
//                       showTextEditingWidget = true;
//                       textBorderWidget = false;
//                     });
//                     await clearContainerFlag();
//                   }),
//                   Image.asset('assets/images/line_c.png'),
//                   _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
//                     setState(() {
//                       showKeywordContainerFlag = false;
//                     });
//                   }),
//                 ],
//               ),
//               SizedBox(height: 10.h),
//               // Scrollable section for title input and checkbox list
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Container(
//                     color: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 12.0, vertical: 8.0), // Reduced padding for the whole container
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Input field and add title button
//                         Row(
//                           children: [
//                             Expanded(
//                               child: TextField(
//                                 controller: _titleController,
//                                 decoration: InputDecoration(
//                                   hintText: "Input custom title",
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 12.0, vertical: 8.0), // Reduced padding inside TextField
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 8),
//                             ElevatedButton(
//                               onPressed: _addCustomTitle,
//                               style: ElevatedButton.styleFrom(
//                                 padding: EdgeInsets.symmetric(horizontal: 12), // Reduced button padding
//                               ),
//                               child: Text("Add title"),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 12), // Reduced spacing between sections
//
//                         // List of checkboxes
//                         Column(
//                           children: selectedOptions.keys.map((option) {
//                             return Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 4.0),
//                               child: Row(
//                                 children: [
//                                   Checkbox(
//                                     value: selectedOptions[option],
//                                     activeColor: Theme.of(context).primaryColor,
//                                     onChanged: (bool? value) {
//                                       setState(() {
//                                         selectedOptions[option] = value ?? false;
//                                         if (value == true) {
//                                           // Add the option if selected
//                                           if (!selectedItems.contains(option)) selectedItems.add(option);
//                                         } else {
//                                           // Remove the option if deselected
//                                           selectedItems.remove(option);
//                                         }
//                                       });
//                                     },
//                                     materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Expanded(
//                                     child: Text(
//                                       option,
//                                       style: const TextStyle(fontSize: 16),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }).toList(),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   /// created level
//   Widget _createdLabelContainer(double containerWidth, double containerHeight, BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           textBorderWidget = false;
//           barcodeBorderWidget = false;
//           qrcodeBorderWidget = false;
//           tableBorderWidget = false;
//           imageBorderWidget = false;
//           timeBorderWidget = false;
//           emojiIconBorderWidget = false;
//           lineBorderWidget = false;
//           serialBorderWidget = false;
//           figureBorderWidget = false;
//           tableCellColor = false;
//
//           selectedOptions.updateAll((key, value) => false);
//           selectedItems.clear();
//         });
//       },
//       child: RepaintBoundary(
//         key: globalKey,
//         child: Container(
//           width: containerWidth,
//           height: containerHeight,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: showBackgroundImageContainerWidget ? BorderRadius.circular(16) : null,
//           ),
//           child: Stack(
//             children: [
//               if (showTableWidget)
//                 for (var i = 0; i < tableCodes.length; i++)
//                   Positioned(
//                     left: tableOffsets[i].dx,
//                     top: tableOffsets[i].dy,
//                     child: GestureDetector(
//                       onPanUpdate: (details) {
//                         if (tableBorderWidget == true && selectedTableCodeIndex == i) {
//                           setState(() {
//                             tableOffsets[i] = Offset(
//                               tableOffsets[i].dx + details.delta.dx,
//                               tableOffsets[i].dy + details.delta.dy,
//                             );
//                           });
//                         }
//                       },
//                       onTapDown: (details) {
//                         setState(() {
//                           tableBorderWidget = true;
//                           showTableContainerFlag = true;
//
//                           showTextEditingContainerFlag = false;
//                           showBarcodeContainerFlag = false;
//                           showQrcodeContainerFlag = false;
//                           showImageContainerFlag = false;
//                           showEmojiContainerFlag = false;
//                           showSerialContainerFlag = false;
//                           showDateContainerFlag = false;
//                           showFigureContainerFlag = false;
//                           showLineContainerFlag = false;
//                           textBorderWidget = false;
//                           barcodeBorderWidget = false;
//                           qrcodeBorderWidget = false;
//                           imageBorderWidget = false;
//                           emojiIconBorderWidget = false;
//                           serialBorderWidget = false;
//                           figureBorderWidget = false;
//                           lineBorderWidget = false;
//                           tableCellColor = false;
//                           selectedTableCodeIndex = i;
//                         });
//                       },
//                       child: TableWidgetClass(
//                         context: context,
//                         tableIndex: i,
//                         columnSliderValueChange: (double newValue) {
//                           setState(() {
//                             columnWidths[i][selectedColIndex[i]] = newValue;
//                           });
//                         },
//                         rowSliderValueChange: (double newValue) {
//                           setState(() {
//                             rowHeights[i][selectedRowIndex[i]] = newValue;
//                           });
//                         },
//                       ),
//                     ),
//                   ),
//               if (showTextEditingWidget || showDateContainerWidget)
//                 for (var i = 0; i < textCodes.length; i++)
//                   Positioned(
//                     left: textCodeOffsets[i].dx,
//                     top: textCodeOffsets[i].dy,
//                     child: GestureDetector(
//                         onPanUpdate: (details) {
//                           if (textBorderWidget == true && selectedTextCodeIndex == i) {
//                             setState(() {
//                               textCodeOffsets[i] = Offset(
//                                 textCodeOffsets[i].dx + details.delta.dx,
//                                 textCodeOffsets[i].dy + details.delta.dy,
//                               );
//                             });
//                           }
//                         },
//                         onTapDown: (details) {
//                           setState(() {
//                             textBorderWidget = true;
//                             barcodeBorderWidget = false;
//                             qrcodeBorderWidget = false;
//                             imageBorderWidget = false;
//                             emojiIconBorderWidget = false;
//                             timeBorderWidget = false;
//                             tableBorderWidget = false;
//                             lineBorderWidget = false;
//                             lineBorderWidget = false;
//                             figureBorderWidget = false;
//                             serialBorderWidget = false;
//                             selectedTextCodeIndex = i;
//                             selectedTimeCodeIndex = i;
//                             if (selectTimeTextScanInt[i] == 1) {
//                               showTextEditingContainerFlag = true;
//                               showBarcodeContainerFlag = false;
//                               showQrcodeContainerFlag = false;
//                               showTableContainerFlag = false;
//                               showImageContainerFlag = false;
//                               showEmojiContainerFlag = false;
//                               showSerialContainerFlag = false;
//                               showDateContainerFlag = false;
//                               showFigureContainerFlag = false;
//                               showLineContainerFlag = false;
//                             } else if (selectTimeTextScanInt[i] == 2) {
//                               showTextEditingContainerFlag = true;
//                               showBarcodeContainerFlag = false;
//                               showQrcodeContainerFlag = false;
//                               showTableContainerFlag = false;
//                               showImageContainerFlag = false;
//                               showEmojiContainerFlag = false;
//                               showSerialContainerFlag = false;
//                               showDateContainerFlag = false;
//                               showFigureContainerFlag = false;
//                               showLineContainerFlag = false;
//                             } else if (selectTimeTextScanInt[i] == 3) {
//                               showDateContainerFlag = true;
//                               showTextEditingContainerFlag = false;
//                               showBarcodeContainerFlag = false;
//                               showQrcodeContainerFlag = false;
//                               showTableContainerFlag = false;
//                               showImageContainerFlag = false;
//                               showEmojiContainerFlag = false;
//                               showSerialContainerFlag = false;
//                               showFigureContainerFlag = false;
//                               showLineContainerFlag = false;
//                             }
//                           });
//                         },
//                         child: InkWell(
//                           onDoubleTap: () {
//                             if (selectTimeTextScanInt[i] == 1) {
//                               _showTextInputDialog(selectedTextCodeIndex, context);
//                             } else if (selectTimeTextScanInt[i] == 2) {
//                               _showTextInputDialog(selectedTextCodeIndex, context);
//                             }
//                           },
//                           child: TextEditingContainer(
//                             labelText: textCodes[i],
//                             textIndex: i,
//                             isBold: updateTextBold[i],
//                             isItalic: updateTextItalic[i],
//                             isUnderline: updateTextUnderline[i],
//                             textAlignment: updateTextAlignment[i],
//                             textFontSize: updateTextFontSize[i],
//                           ),
//                         )),
//                   ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOptionsContainer(BuildContext context, double screenWidth) {
//     return Stack(children: [
//       Container(
//         padding: REdgeInsets.only(bottom: 30.h),
//         margin: REdgeInsets.only(top: 10.h),
//         alignment: Alignment.topCenter,
//         child: Image.asset('assets/icons/rectangle.png'),
//       ),
//       Container(
//         margin: REdgeInsets.only(top: 10.h),
//         width: screenWidth,
//         decoration: BoxDecoration(
//           color: const Color(0xff5DBCFF).withOpacity(0.13),
//           borderRadius: BorderRadius.all(Radius.circular(13.w)),
//         ),
//         child: Column(
//           children: [
//             _buildOptionRow(
//               [
//                 _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () {
//                   setState(() {
//                     showTextEditingContainerFlag = false;
//                   });
//                 }),
//                 const SizedBox(
//                   width: 260,
//                 )
//               ],
//             ),
//             SizedBox(height: 10.h),
//             Expanded(
//               child: SingleChildScrollView(
//                 child: _buildOptions(context, screenWidth),
//               ),
//             ),
//           ],
//         ),
//       ),
//     ]);
//   }
//
//   Widget _buildOptions(context, screenWidth) {
//     return Container(
//       height: 232.h,
//       width: screenWidth,
//       color: Colors.white,
//       padding: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       child: Column(
//         children: [
//           _buildOptionRow(
//             [
//               _buildIconButton('assets/icons/table.png', AppLocalizations.of(context)!.content, () {
//                 setState(() {
//                   showKeywordContainerFlag = true;
//                   showTableWidget = true;
//                   generateTableCode();
//                 });
//               }),
//               _buildIconButton('assets/icons/text.png', AppLocalizations.of(context)!.text, () {
//                 setState(() {
//                   showTextEditingWidget = true;
//                   showTextEditingContainerFlag = true;
//                   generateTextCode('Double Click here', 1);
//                 });
//               }),
//               _buildIconButton('assets/icons/table.png', AppLocalizations.of(context)!.table, () {
//                 setState(() {
//                   showTableContainerFlag = true;
//                   showTableWidget = true;
//                   generateTableCode();
//                 });
//               }),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildOptionRow(List<Widget> children) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: children,
//     );
//   }
//
//   Widget _buildIconButton(String imagePath, String label, VoidCallback onPressed) {
//     return InkWell(
//       onTap: onPressed,
//       child: SizedBox(
//         width: 60.w,
//         child: Column(
//           children: [
//             IconButton(
//               onPressed: onPressed,
//               icon: Image.asset(
//                 imagePath,
//                 width: 24.w,
//                 height: 24.h,
//               ),
//               color: Colors.grey,
//             ),
//             Text(
//               label,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: ScreenUtil().setSp(12),
//                 color: Colors.black45,
//                 fontFamily: 'Poppins-Regular',
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   final TextEditingController inputSaveController = TextEditingController();
//
//   /// Image Compress function
//   Future<Uint8List?> compressBitmapData(Uint8List? bitmapData) async {
//     try {
//       var result = await FlutterImageCompress.compressWithList(
//         bitmapData!,
//         minHeight: 200,
//         minWidth: 500,
//         quality: 10,
//       );
//       return result;
//     } catch (e) {
//       debugPrint('Error compressing bitmap data: $e');
//       return null;
//     }
//   }
//
//   /// Clean List
//   Future<void> widgetListClean(String selectPlatform) async {
//     // text code clean
//     textBorderWidget = false;
//     textCodes.clear();
//     textCodeOffsets.clear();
//     updateTextBold.clear();
//     updateTextUnderline.clear();
//     updateTextItalic.clear();
//     updateTextFontSize.clear();
//     updateTextAlignment.clear();
//     textContainerRotations.clear();
//     updateTextWidthSize.clear();
//     selectTimeTextScanInt.clear();
//
//     // barcode list clean
//     barcodeBorderWidget = false;
//     barCodes.clear();
//     brFontSizeData.clear();
//     calculatedWidth.clear();
//     barCodeOffsets.clear();
//     updateBarcodeHeight.clear();
//     updateBarcodeWidth.clear();
//     barCodesContainerRotations.clear();
//
//     // qr code list clean
//     qrcodeBorderWidget = false;
//     qrCodes.clear();
//     qrCodeOffsets.clear();
//     qrCodesContainerRotations.clear();
//     updateQrcodeSize.clear();
//
//     // table list clean
//     tableBorderWidget = false;
//     tableCellColor = false;
//     tableCodes.clear();
//     tableOffsets.clear();
//     updateTableRow.clear();
//     updateTableColumn.clear();
//     columnWidths.clear();
//     rowHeights.clear();
//     updateTableCellWidth.clear();
//     selectedRowIndex.clear();
//     selectedColIndex.clear();
//     cellTexts.clear();
//     tableTextAlignment.clear();
//     tableTextBold.clear();
//     tableTextUnderline.clear();
//     tableTextItalic.clear();
//     tableTextFontSize.clear();
//
//     // image list clean
//     imageBorderWidget = false;
//     imageCodes.clear();
//     imageOffsets.clear();
//     updateImageSize.clear();
//     imageCodesContainerRotations.clear();
//
//     //scan list clean
//     scanCodes.clear();
//     scanCodeOffsets.clear();
//
//     // emoji list clean
//     emojiIconBorderWidget = false;
//     emojiCodes.clear();
//     emojiCodeOffsets.clear();
//     selectedEmojiIcons.clear();
//     updateEmojiWidth.clear();
//     storeEmojiIcon.clear();
//     emojiCodesContainerRotations.clear();
//
//     //serial number list
//     serialBorderWidget = false;
//     prefixNumber.clear();
//     suffixNumber.clear();
//     startingValue.clear();
//     incrementNumber.clear();
//     serialOffsets.clear();
//     updateSerialBold.clear();
//     updateSerialUnderline.clear();
//     updateSerialItalic.clear();
//     updateSerialFontSize.clear();
//     updateSerialAlignment.clear();
//     serialContainerRotations.clear();
//     updateSerialWidthSize.clear();
//
//     //figure Figure clean
//     figureBorderWidget = false;
//     figureCodes.clear();
//     figureOffsets.clear();
//     isRectangaleUpdate.clear();
//     isRoundRectangaleUpdate.clear();
//     isCircularFixedUpdate.clear();
//     isCircularNotFixedUpdate.clear();
//     updateFigureLineWidthSize.clear();
//     updateFigureWidth.clear();
//     updateFigureHeight.clear();
//     figureCodesContainerRotations.clear();
//
//     //line list clean
//     lineBorderWidget = false;
//     lineCodes.clear();
//     lineOffsets.clear();
//     lineCodesContainerRotations.clear();
//     updateSliderLineWidth.clear();
//     isDottedLineUpdate.clear();
//     updateLineWidth.clear();
//     updateSliderLineWidth.clear();
//     updateSerialFontSize.clear();
//     updateSerialAlignment.clear();
//     serialContainerRotations.clear();
//     updateSerialWidthSize.clear();
//
//     //background image List clean
//     fetchedCategories.clear();
//     fetchedImages.clear();
//
//     showTextEditingContainerFlag = false;
//     showBarcodeContainerFlag = false;
//     showQrcodeContainerFlag = false;
//     showTableContainerFlag = false;
//     showImageContainerFlag = false;
//     showDateContainerFlag = false;
//     showEmojiContainerFlag = false;
//     showSerialContainerFlag = false;
//     showFigureContainerFlag = false;
//     showLineContainerFlag = false;
//     showBackgroundImageContainerWidget = false;
//     showBackgroundImageContainerFlag = false;
//   }
//
//   @override
//   void dispose() {
//     startingValue.clear();
//     incrementNumber.clear();
//     inputFocusNode.dispose();
//     for (var controller in textControllers.values) {
//       controller.dispose();
//     }
//     for (var controller in serialTextControllers.values) {
//       controller.dispose();
//     }
//     for (var controller in barCodesControllers.values) {
//       controller.dispose();
//     }
//     for (var controller in qrCodesControllers.values) {
//       controller.dispose();
//     }
//     inputSaveController.dispose();
//
//     super.dispose();
//   }
//
//   /// Clear All Widget Container
//   Future<void> clearContainerFlag() async {
//     showTextEditingContainerFlag = false;
//     showBarcodeContainerFlag = false;
//     showQrcodeContainerFlag = false;
//     showTableContainerFlag = false;
//     showImageContainerFlag = false;
//     showDateContainerFlag = false;
//     showEmojiContainerFlag = false;
//     showLineContainerFlag = false;
//     showFigureContainerFlag = false;
//     showSerialContainerFlag = false;
//     showBackgroundImageContainerFlag = false;
//     showKeywordContainerFlag = false;
//   }
//
//   /// Show text editing container
//   Widget _showTextEditingContainer(double screenWidth) {
//     return SingleChildScrollView(
//       child: Stack(children: [
//         Container(
//           padding: REdgeInsets.only(bottom: 30.h),
//           margin: REdgeInsets.only(top: 10.h),
//           alignment: Alignment.topCenter,
//           child: Image.asset('assets/icons/rectangle.png'),
//         ),
//         Container(
//           margin: REdgeInsets.only(top: 15.h),
//           width: screenWidth,
//           decoration: BoxDecoration(
//             color: const Color(0xff5DBCFF).withOpacity(0.13),
//             borderRadius: BorderRadius.all(Radius.circular(13.w)),
//           ),
//           child: Column(
//             children: [
//               _buildOptionRow(
//                 [
//                   _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
//                     setState(() {
//                       showTextEditingWidget = true;
//                       textBorderWidget = false;
//                     });
//                     await clearContainerFlag();
//                   }),
//                   Image.asset('assets/images/line_c.png'),
//                   _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
//                     setState(() {
//                       showTextEditingContainerFlag = false;
//                       deleteTextCode(selectedTextCodeIndex);
//                     });
//                   }),
//                   /*_buildTextIonButton(
//                       'assets/icons/multiple.png', 'Multiple', () {}),
//                   _buildTextIonButton(
//                       'assets/icons/mirroring_icon.png', 'Mirroring', () {}),
//                   _buildTextIonButton(
//                       'assets/icons/lock_icon.png', 'Lock', () {}),*/
//                   _buildTextIonButton('assets/icons/rotated_icon.png', AppLocalizations.of(context)!.rotate, () {
//                     setState(() {
//                       if (textContainerRotations[selectedTextCodeIndex] == 0.0) {
//                         // Rotate to vertical
//                         textContainerRotations[selectedTextCodeIndex] = -90 * pi / 180;
//                       } else if (textContainerRotations[selectedTextCodeIndex] == -90 * pi / 180) {
//                         // Rotate to horizontal
//                         textContainerRotations[selectedTextCodeIndex] = pi;
//                       } else if (textContainerRotations[selectedTextCodeIndex] == pi) {
//                         // Rotate back to vertical
//                         textContainerRotations[selectedTextCodeIndex] = 90 * pi / 180;
//                       } else if (textContainerRotations[selectedTextCodeIndex] == 90 * pi / 180) {
//                         // Rotate to horizontal
//                         textContainerRotations[selectedTextCodeIndex] = 0.0;
//                       }
//                     });
//                   }),
//                 ],
//               ),
//               SizedBox(height: 10.h),
//               Container(height: 180.h, color: Colors.white, child: _textEditingOptions(context, screenWidth)),
//             ],
//           ),
//         ),
//       ]),
//     );
//   }
//
//   Widget _textEditingOptions(context, screenWidth) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: [
//         //SizedBox(height: 60.h),
//         _textEditingOptionRow([
//           IconButton(
//             onPressed: () {
//               _toggleBold(updateTextBold, selectedTextCodeIndex);
//             },
//             icon: Icon(
//               updateTextBold[selectedTextCodeIndex] ? Icons.format_bold : Icons.format_bold,
//               color: updateTextBold[selectedTextCodeIndex] ? Colors.black : Colors.grey,
//             ),
//           ),
//           IconButton(
//             onPressed: () {
//               _toggleUnderline(updateTextUnderline, selectedTextCodeIndex);
//             },
//             icon: Icon(
//               updateTextUnderline[selectedTextCodeIndex] ? Icons.format_underline : Icons.format_underline,
//               color: updateTextUnderline[selectedTextCodeIndex] ? Colors.black : Colors.grey,
//             ),
//           ),
//           IconButton(
//               onPressed: () {
//                 _toggleItalic(updateTextItalic, selectedTextCodeIndex);
//               },
//               icon: Icon(
//                 updateTextItalic[selectedTextCodeIndex] ? Icons.format_italic : Icons.format_italic,
//                 color: updateTextItalic[selectedTextCodeIndex] ? Colors.black : Colors.grey,
//               )),
//           SizedBox(width: 60.w),
//           IconButton(
//             onPressed: () {
//               _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.left);
//               updateTextAlignment[selectedTextCodeIndex] = TextAlign.left;
//             },
//             icon: Icon(
//               selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
//                   ? Icons.format_align_left
//                   : Icons.error,
//               color: updateTextAlignment[selectedTextCodeIndex] == TextAlign.left ? Colors.black : Colors.grey,
//             ),
//           ),
//           IconButton(
//             onPressed: () {
//               _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.center);
//               updateTextAlignment[selectedTextCodeIndex] = TextAlign.center;
//             },
//             icon: Icon(
//               selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
//                   ? Icons.format_align_center
//                   : Icons.error,
//               color: TextAlign.center == updateTextAlignment[selectedTextCodeIndex] ? Colors.black : Colors.grey,
//             ),
//           ),
//           IconButton(
//             onPressed: () {
//               _changeAlignment(updateTextAlignment, selectedTextCodeIndex, TextAlign.right);
//               updateTextAlignment[selectedTextCodeIndex] = TextAlign.right;
//             },
//             icon: Icon(
//               selectedTextCodeIndex >= 0 && selectedTextCodeIndex < updateTextAlignment.length
//                   ? Icons.format_align_right
//                   : Icons.error,
//               color: TextAlign.right == updateTextAlignment[selectedTextCodeIndex] ? Colors.black : Colors.grey,
//             ),
//           ),
//         ]),
//         Padding(
//           padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(AppLocalizations.of(context)!.textFontSize, style: bodySmall.copyWith(fontFamily: pMedium)),
//               Slider(
//                 min: 8,
//                 max: 100,
//                 value: updateTextFontSize[selectedTextCodeIndex],
//                 onChanged: (value) {
//                   setState(() {
//                     updateTextFontSize[selectedTextCodeIndex] = value;
//                   });
//                 },
//               ),
//               Container(
//                 height: 20,
//                 width: 32,
//                 decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
//                 child: Center(
//                   child: Text(
//                     updateTextFontSize[selectedTextCodeIndex].toString(),
//                     style: const TextStyle(color: Colors.black),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 65.h),
//         /*Padding(
//           padding: REdgeInsets.symmetric(horizontal: 8),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Character arrangement',
//                   style: bodySmall.copyWith(fontFamily: pMedium)),
//               IconButton(
//                   onPressed: () {},
//                   icon: Image.asset(
//                     'assets/icons/horizontal_icon.png',
//                   )),
//               IconButton(
//                   onPressed: () {},
//                   icon: Image.asset('assets/icons/vertical_icon.png')),
//               IconButton(
//                   onPressed: () {},
//                   icon: Image.asset('assets/icons/curved_icon.png')),
//             ],
//           ),
//         ),
//         Padding(
//           padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Wrap by word', style: bodySmall),
//               GestureDetector(
//                 onTap: warpByWordSwitch,
//                 child: Container(
//                   width: 60,
//                   height: 30,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(15),
//                     color: _wrapByWord ? Colors.green : Colors.grey,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: _wrapByWord
//                         ? MainAxisAlignment.end
//                         : MainAxisAlignment.start,
//                     children: [
//                       Container(
//                         width: 24,
//                         height: 24,
//                         margin: const EdgeInsets.symmetric(horizontal: 2),
//                         decoration: BoxDecoration(
//                           shape: BoxShape.rectangle,
//                           borderRadius: BorderRadius.circular(12),
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         Padding(
//           padding: REdgeInsets.symmetric(horizontal: 8, vertical: 5),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Reverse Type', style: bodySmall),
//               GestureDetector(
//                 onTap: reverseTypeSwitch,
//                 child: Container(
//                   width: 60,
//                   height: 30,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(15),
//                     color: _reverseType ? Colors.green : Colors.grey,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: _reverseType
//                         ? MainAxisAlignment.end
//                         : MainAxisAlignment.start,
//                     children: [
//                       Container(
//                         width: 24,
//                         height: 24,
//                         margin: const EdgeInsets.symmetric(horizontal: 2),
//                         decoration: BoxDecoration(
//                           shape: BoxShape.rectangle,
//                           borderRadius: BorderRadius.circular(12),
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),*/
//       ],
//     );
//   }
//
//   Widget _buildTextIonButton(String imagePath, String label, VoidCallback onPressed) {
//     return SizedBox(
//       child: Column(
//         children: [
//           IconButton(
//             onPressed: onPressed,
//             icon: Image.asset(
//               imagePath,
//               width: 24.w,
//               height: 24.h,
//             ),
//             color: Colors.grey,
//           ),
//           Text(
//             label,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: ScreenUtil().setSp(12),
//               color: Colors.black45,
//               fontFamily: 'Poppins-Regular',
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _textEditingOptionRow(List<Widget> children) {
//     return Row(
//       children: children,
//     );
//   }
//
//   /// TextCode functionality
//   void _toggleBold(List<bool> updateTextBold, int selectedTextCodeIndex) {
//     setState(() {
//       final previousText = textEditingController.text;
//       isBold = !isBold;
//       if (isBold) {
//         updateTextBold[selectedTextCodeIndex] = true;
//       } else {
//         updateTextBold[selectedTextCodeIndex] = false;
//       }
//       undoStack.add(previousText);
//       _applyChanges();
//     });
//   }
//
//   void _toggleUnderline(List<bool> updateTextUnderline, int selectedTextCodeIndex) {
//     setState(() {
//       final previousText = textEditingController.text;
//       isUnderline = !isUnderline;
//       if (isUnderline) {
//         updateTextUnderline[selectedTextCodeIndex] = true;
//       } else {
//         updateTextUnderline[selectedTextCodeIndex] = false;
//       }
//       undoStack.add(previousText);
//       _applyChanges();
//     });
//   }
//
//   void _toggleItalic(List<bool> updateTextItalic, int selectedTextCodeIndex) {
//     setState(() {
//       final previousText = textEditingController.text;
//       isItalic = !isItalic;
//       if (isItalic) {
//         updateTextItalic[selectedTextCodeIndex] = true;
//       } else {
//         updateTextItalic[selectedTextCodeIndex] = false;
//       }
//       undoStack.add(previousText);
//       _applyChanges();
//     });
//   }
//
//   void _changeAlignment(List<TextAlign> updateTextAlignment, int selectedTextCodeIndex, TextAlign alignment) {
//     setState(() {
//       final previousText = textEditingController.text;
//       textAlignment = alignment;
//       updateTextAlignment[selectedTextCodeIndex] = alignment;
//       undoStack.add(previousText);
//       _applyChanges();
//     });
//   }
//
//   void _applyChanges() {
//     textEditingController.value = TextEditingValue(
//       text: currentText,
//       selection: TextSelection.collapsed(offset: currentText.length),
//     );
//   }
//
//   /// Show table container
//   Widget _showTableContainer(double screenWidth) {
//     return Stack(children: [
//       Container(
//         padding: REdgeInsets.only(bottom: 30.h),
//         margin: REdgeInsets.only(top: 10.h),
//         alignment: Alignment.topCenter,
//         child: Image.asset('assets/icons/rectangle.png'),
//       ),
//       Container(
//         margin: REdgeInsets.only(top: 15.h),
//         width: screenWidth,
//         decoration: BoxDecoration(
//           color: const Color(0xff5DBCFF).withOpacity(0.13),
//           borderRadius: BorderRadius.all(Radius.circular(13.w)),
//         ),
//         child: Column(
//           children: [
//             _buildOptionRow([
//               _buildIconButton('assets/icons/template.png', AppLocalizations.of(context)!.template, () async {
//                 setState(() {
//                   showTableWidget = true;
//                   tableBorderWidget = false;
//                   tableCellColor = false;
//                 });
//                 await clearContainerFlag();
//               }),
//               Image.asset('assets/images/line_c.png'),
//               _buildTextIonButton('assets/icons/delete_icon.png', AppLocalizations.of(context)!.delete, () {
//                 setState(() {
//                   showTableContainerFlag = false;
//                   deleteTableCode(selectedTableCodeIndex);
//                 });
//               }),
//             ]),
//             SizedBox(height: 15.h),
//             showStyleContainer
//                 ? Expanded(child: SingleChildScrollView(child: _tableTextEditingOptions()))
//                 : Expanded(
//                     child: SingleChildScrollView(
//                     child: Container(
//                       color: Colors.white,
//                       padding: REdgeInsets.symmetric(horizontal: 15, vertical: 20),
//                       child: Column(
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               InkWell(
//                                 onTap: () {
//                                   addColumn();
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Image.asset('assets/icons/inset_colum_icon.png'),
//                                     SizedBox(
//                                       height: 14.h,
//                                       child: Text(AppLocalizations.of(context)!.insertColum),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               InkWell(
//                                 onTap: () {
//                                   addRow();
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Image.asset('assets/icons/insert_row_icon.png'),
//                                     SizedBox(
//                                       height: 14.h,
//                                       child: Text(AppLocalizations.of(context)!.insertRow),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               InkWell(
//                                 onTap: () {
//                                   removeColumn();
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Image.asset('assets/icons/delete_colum_icon.png'),
//                                     SizedBox(
//                                       height: 14.h,
//                                       child: Text(AppLocalizations.of(context)!.deleteColumn),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               InkWell(
//                                 onTap: () {
//                                   removeRow();
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.center,
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Image.asset('assets/icons/delete_row_icon.png'),
//                                     const SizedBox(height: 8),
//                                     SizedBox(
//                                       height: 14.h,
//                                       child: Text(AppLocalizations.of(context)!.deleteRow),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             ],
//                           ),
//                           SizedBox(height: 20.h),
//                           CustomSlider(
//                             context: context,
//                             text: AppLocalizations.of(context)!.lineWidth,
//                             initialValue: updateTableCellWidth[selectedTableCodeIndex],
//                             minValue: 2.0,
//                             maxValue: 10.0,
//                             onChanged: (value) {
//                               setState(() {
//                                 updateTableCellWidth[selectedTableCodeIndex] = value;
//                               });
//                             },
//                           ),
//                           SizedBox(height: 15.h),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               SizedBox(
//                                 height: 25.h,
//                                 width: 100.w,
//                                 child: Text(AppLocalizations.of(context)!.rowHeight, style: bodySmall),
//                               ),
//                               SizedBox(
//                                 width: 198.w,
//                                 child: Slider(
//                                   min: 10,
//                                   max: 300,
//                                   value: selectedRowIndex[selectedTableCodeIndex] >= 0 &&
//                                           selectedRowIndex[selectedTableCodeIndex] <
//                                               rowHeights[selectedTableCodeIndex].length
//                                       ? rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                           .clamp(10, 300)
//                                       : 20,
//                                   activeColor: primaryBlue,
//                                   onChanged: (value) {
//                                     setState(() {
//                                       if (selectedRowIndex[selectedTableCodeIndex] >= 0 &&
//                                           selectedRowIndex[selectedTableCodeIndex] <
//                                               rowHeights[selectedTableCodeIndex].length) {
//                                         rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]] =
//                                             value;
//                                       }
//                                     });
//                                   },
//                                 ),
//                               ),
//                               Container(
//                                 height: 20.0,
//                                 width: 32.0,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   border: Border.all(color: Colors.grey),
//                                 ),
//                                 child: Center(
//                                   child: Text(
//                                     selectedRowIndex[selectedTableCodeIndex] >= 0 &&
//                                             selectedRowIndex[selectedTableCodeIndex] <
//                                                 rowHeights[selectedTableCodeIndex].length
//                                         ? rowHeights[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                             .toStringAsFixed(0)
//                                         : '0',
//                                     style: const TextStyle(color: Colors.black),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: 15.h),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               SizedBox(
//                                 height: 25.h,
//                                 width: 100.w,
//                                 child: Text(AppLocalizations.of(context)!.columnWidth, style: bodySmall),
//                               ),
//                               SizedBox(
//                                 width: 198.w,
//                                 child: Slider(
//                                   min: 10,
//                                   max: 300,
//                                   value: selectedColIndex[selectedTableCodeIndex] >= 0 &&
//                                           selectedColIndex[selectedTableCodeIndex] <
//                                               columnWidths[selectedTableCodeIndex].length
//                                       ? columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]]
//                                           .clamp(10, 300)
//                                       : 20,
//                                   activeColor: primaryBlue,
//                                   onChanged: (value) {
//                                     setState(() {
//                                       if (selectedColIndex[selectedTableCodeIndex] >= 0 &&
//                                           selectedColIndex[selectedTableCodeIndex] <
//                                               columnWidths[selectedTableCodeIndex].length) {
//                                         columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]] =
//                                             value;
//                                       }
//                                     });
//                                   },
//                                 ),
//                               ),
//                               Container(
//                                 height: 20.0,
//                                 width: 32.0,
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   border: Border.all(color: Colors.grey),
//                                 ),
//                                 child: Center(
//                                   child: Text(
//                                     selectedColIndex[selectedTableCodeIndex] >= 0 &&
//                                             selectedColIndex[selectedTableCodeIndex] <
//                                                 columnWidths[selectedTableCodeIndex].length
//                                         ? columnWidths[selectedTableCodeIndex][selectedColIndex[selectedTableCodeIndex]]
//                                             .toStringAsFixed(0)
//                                         : '0',
//                                     style: const TextStyle(color: Colors.black),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   )),
//             Container(
//               padding: REdgeInsets.symmetric(horizontal: 15),
//               height: 50,
//               width: screenWidth,
//               color: Colors.grey.shade300,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   TextButton(
//                       onPressed: () {
//                         setState(() {
//                           showStyleContainer = false;
//                         });
//                       },
//                       child: Text(
//                         AppLocalizations.of(context)!.table,
//                         style: showStyleContainer ? bodySmall : bodySmall.copyWith(color: Colors.blue),
//                       )),
//                   TextButton(
//                       onPressed: () {
//                         setState(() {
//                           showStyleContainer = !showStyleContainer;
//                         });
//                       },
//                       child: Text(
//                         AppLocalizations.of(context)!.text,
//                         style: showStyleContainer ? bodySmall.copyWith(color: Colors.blue) : bodySmall,
//                       ))
//                 ],
//               ),
//             )
//           ],
//         ),
//       ),
//     ]);
//   }
//
//   Widget _tableTextEditingOptions() {
//     return Container(
//       color: Colors.white,
//       height: 130.h,
//       child: Padding(
//         padding: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             // Style Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 SizedBox(
//                   width: 100.w,
//                   child: Row(
//                     children: [
//                       // Text Bold icon
//                       IconButton(
//                         onPressed: () {
//                           _tableToggleBold();
//                         },
//                         icon: Icon(
//                           tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                   [selectedColIndex[selectedTableCodeIndex]]
//                               ? Icons.format_bold
//                               : Icons.format_bold,
//                           color: tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                   [selectedColIndex[selectedTableCodeIndex]]
//                               ? Colors.black
//                               : Colors.grey,
//                         ),
//                       ),
//
//                       // Text underline icon
//                       IconButton(
//                         onPressed: () {
//                           _tableToggleUnderline();
//                         },
//                         icon: Icon(
//                           tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                   [selectedColIndex[selectedTableCodeIndex]]
//                               ? Icons.format_underline
//                               : Icons.format_underline,
//                           color: tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                   [selectedColIndex[selectedTableCodeIndex]]
//                               ? Colors.black
//                               : Colors.grey,
//                         ),
//                       ),
//
//                       // Text Italic icon
//                       IconButton(
//                           onPressed: () {
//                             _tableToggleItalic();
//                           },
//                           icon: Icon(
//                             tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                     [selectedColIndex[selectedTableCodeIndex]]
//                                 ? Icons.format_italic
//                                 : Icons.format_italic,
//                             color: tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                     [selectedColIndex[selectedTableCodeIndex]]
//                                 ? Colors.black
//                                 : Colors.grey,
//                           )),
//                     ],
//                   ),
//                 ),
//
//                 // Table Text Alignment icon
//                 SizedBox(
//                   width: 75.w,
//                   child: Row(
//                     children: [
//                       IconButton(
//                         onPressed: () {
//                           _tableTextChangeAlignment(Alignment.centerLeft);
//                         },
//                         icon: Icon(
//                           Icons.format_align_left,
//                           color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                       [selectedColIndex[selectedTableCodeIndex]] ==
//                                   Alignment.centerLeft
//                               ? Colors.black
//                               : Colors.grey,
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: () {
//                           _tableTextChangeAlignment(Alignment.center);
//                         },
//                         icon: Icon(
//                           Icons.format_align_center,
//                           color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                       [selectedColIndex[selectedTableCodeIndex]] ==
//                                   Alignment.center
//                               ? Colors.black
//                               : Colors.grey,
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: () {
//                           _tableTextChangeAlignment(Alignment.centerRight);
//                         },
//                         icon: Icon(
//                           Icons.format_align_right,
//                           color: tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                       [selectedColIndex[selectedTableCodeIndex]] ==
//                                   Alignment.centerRight
//                               ? Colors.black
//                               : Colors.grey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               ],
//             ),
//             SizedBox(height: 10.w),
//
//             // Text font Size section
//             Padding(
//               padding: REdgeInsets.only(left: 7, right: 10),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(AppLocalizations.of(context)!.textFontSize, style: bodySmall.copyWith(fontFamily: pMedium)),
//                   Slider(
//                     min: 15,
//                     max: 100,
//                     value: tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                         [selectedColIndex[selectedTableCodeIndex]],
//                     onChanged: (value) {
//                       setState(() {
//                         tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                             [selectedColIndex[selectedTableCodeIndex]] = value;
//                       });
//                     },
//                   ),
//                   Container(
//                     height: 20,
//                     width: 32,
//                     decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey)),
//                     child: Center(
//                       child: Text(
//                         tableTextFontSize[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//                                 [selectedColIndex[selectedTableCodeIndex]]
//                             .toStringAsFixed(0),
//                         style: const TextStyle(color: Colors.black),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _tableToggleBold() {
//     if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextBold.length) {
//       isBold = !isBold;
//       tableTextBold[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//           [selectedColIndex[selectedTableCodeIndex]] = isBold;
//       setState(() {});
//     } else {
//       if (kDebugMode) {
//         print('Invalid index: $selectedTableCodeIndex');
//       }
//     }
//   }
//
//   void _tableToggleUnderline() {
//     if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextBold.length) {
//       isUnderline = !isUnderline;
//       tableTextUnderline[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//           [selectedColIndex[selectedTableCodeIndex]] = isUnderline;
//       setState(() {});
//     } else {
//       if (kDebugMode) {
//         print('Invalid index: $selectedTableCodeIndex');
//       }
//     }
//   }
//
//   void _tableToggleItalic() {
//     if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextItalic.length) {
//       isItalic = !isItalic;
//       tableTextItalic[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//           [selectedColIndex[selectedTableCodeIndex]] = isItalic;
//       setState(() {});
//     } else {
//       if (kDebugMode) {
//         print('Invalid index: $selectedTableCodeIndex');
//       }
//     }
//   }
//
//   void _tableTextChangeAlignment(Alignment newAlignment) {
//     if (selectedTableCodeIndex >= 0 && selectedTableCodeIndex < tableTextAlignment.length) {
//       tableTextAlignment[selectedTableCodeIndex][selectedRowIndex[selectedTableCodeIndex]]
//           [selectedColIndex[selectedTableCodeIndex]] = newAlignment;
//       setState(() {});
//     } else {
//       if (kDebugMode) {
//         print('Invalid index: $selectedTableCodeIndex');
//       }
//     }
//   }
//
//   /// Show input data Dialog Box
//   bool isTextCleared = true;
//   bool isBarcodeTextCleared = true;
//   bool isQrCodesTextCleared = true;
//   bool isSerialTextCleared = true;
//   Map<int, TextEditingController> textControllers = {};
//   Map<int, TextEditingController> serialTextControllers = {};
//   Map<int, TextEditingController> barCodesControllers = {};
//   Map<int, TextEditingController> qrCodesControllers = {};
//   TextEditingController startPageController = TextEditingController(text: '1');
//   TextEditingController endPageController = TextEditingController(text: '5');
//   FocusNode inputFocusNode = FocusNode();
//
//   void _showTextInputDialog(int selectIndex, BuildContext context) {
//     var shouldShowText = widget.selectPlatform == 'Local' || widget.selectPlatform == 'Server';
//
//     if (!textControllers.containsKey(selectIndex)) {
//       textControllers[selectIndex] = TextEditingController(
//         text: shouldShowText ? textCodes[selectIndex] : '',
//       );
//     }
//
//     final TextEditingController? inputTextEditingController = textControllers[selectIndex];
//
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return WillPopScope(
//           onWillPop: () async {
//             inputFocusNode.unfocus();
//             Navigator.of(context).pop();
//             return false;
//           },
//           child: Dialog(
//             alignment: Alignment.bottomCenter,
//             insetPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Container(
//               margin: const EdgeInsets.all(5),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.all(Radius.circular(10.r)),
//                 border: Border.all(color: Colors.black12),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   SizedBox(
//                     width: MediaQuery.of(context).size.width * 0.7,
//                     child: TextFormField(
//                       autofocus: true,
//                       textAlign: TextAlign.center,
//                       controller: inputTextEditingController,
//                       textInputAction: TextInputAction.newline,
//                       maxLines: null,
//                       decoration: InputDecoration(
//                         border: InputBorder.none,
//                         hintText: AppLocalizations.of(context)!.writeContainerTextHere,
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           textCodes[selectIndex] = value;
//                           isTextCleared = value.isEmpty;
//                         });
//                       },
//                     ),
//                   ),
//                   TextButton(
//                     onPressed: () {
//                       final inputTextCode = inputTextEditingController?.text;
//                       if (inputTextCode!.isNotEmpty) {
//                         setState(() {
//                           labelText = inputTextCode;
//                         });
//                       } else {
//                         setState(() {
//                           labelText = "Double click here";
//                         });
//                       }
//                       Navigator.pop(context);
//                     },
//                     child: Text(AppLocalizations.of(context)!.confirm),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     ).then((_) {
//       if (isTextCleared) {
//         shouldShowText ? textCodes[selectIndex] : textCodes[selectIndex] = "Double click here";
//         isTextCleared = false;
//       }
//     });
//   }
//
//   /// Multiple Text Container function
//   void generateTextCode(String textValue, int textCodeFlag) {
//     setState(() {
//       if (textCodeFlag == 1) {
//         switch (UserData.languageCode) {
//           case 'zh-CN':
//             textCodes.add('双击编辑');
//             break;
//           case 'vi-VN':
//             textCodes.add('Nhấp đúp vào đây');
//             break;
//           case 'id-ID':
//             textCodes.add('Klik dua kali di sini');
//             break;
//           case 'fil-PH':
//             textCodes.add('I-double click dito');
//             break;
//           case 'ms-MY':
//             textCodes.add('Klik dua kali di sini');
//             break;
//           case 'th-TH':
//             textCodes.add('ดับเบิลคลิกที่นี่');
//             break;
//           default:
//             textCodes.add('Double Click here');
//         }
//
//         selectedTextCodeIndex = textCodes.length - 1;
//         textBorderWidget = true;
//         textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
//         updateTextBold.add(false);
//         updateTextItalic.add(false);
//         updateTextUnderline.add(false);
//         updateTextAlignment.add(TextAlign.left);
//         updateTextFontSize.add(25.0);
//         selectTimeTextScanInt.add(1);
//         textContainerRotations.add(0.0);
//         updateTextWidthSize.add(215.0);
//         prefixNumber.add('');
//         suffixNumber.add('');
//         incrementNumber.add(0);
//       } else if (textCodeFlag == 2) {
//         textCodes.add(textValue);
//         selectedTextCodeIndex = textCodes.length - 1;
//         textBorderWidget = true;
//         textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
//         updateTextBold.add(false);
//         updateTextItalic.add(false);
//         updateTextUnderline.add(false);
//         updateTextAlignment.add(TextAlign.left);
//         updateTextFontSize.add(15.0);
//         selectTimeTextScanInt.add(2);
//         textContainerRotations.add(0.0);
//         updateTextWidthSize.add(130);
//         prefixNumber.add('');
//         suffixNumber.add('');
//         incrementNumber.add(0);
//       } else if (textCodeFlag == 3) {
//         DateTime currentTime = DateTime.now();
//         String formattedDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').format(currentTime);
//         String completeTextValue = formattedDateTime;
//         textCodes.add(completeTextValue);
//         selectedTextCodeIndex = textCodes.length - 1;
//         textBorderWidget = true;
//         textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
//         updateTextBold.add(false);
//         updateTextItalic.add(false);
//         updateTextUnderline.add(false);
//         updateTextAlignment.add(TextAlign.left);
//         updateTextFontSize.add(15.0);
//         selectTimeTextScanInt.add(3);
//         textContainerRotations.add(0.0);
//         updateTextWidthSize.add(200);
//         prefixNumber.add('');
//         suffixNumber.add('');
//         incrementNumber.add(0);
//       } else if (textCodeFlag == 4) {
//         textCodes.add('1');
//         selectedTextCodeIndex = textCodes.length - 1;
//         textBorderWidget = true;
//         showSerialContainerFlag = true;
//         textCodeOffsets.add(Offset(0, (textCodes.length * 5).toDouble()));
//         updateTextBold.add(false);
//         updateTextItalic.add(false);
//         updateTextUnderline.add(false);
//         updateTextAlignment.add(TextAlign.center);
//         updateTextFontSize.add(25);
//         selectTimeTextScanInt.add(4);
//         textContainerRotations.add(0.0);
//         updateTextWidthSize.add(50);
//         prefixNumber.add('');
//         suffixNumber.add('');
//         incrementNumber.add(1);
//       }
//     });
//   }
//
//   void deleteTextCode(int textIndex) {
//     if (textIndex >= 0 && textIndex < textCodes.length) {
//       textCodes.removeAt(textIndex);
//       textControllers.remove(textIndex);
//       serialTextControllers.remove(textIndex);
//       textBorderWidget = false;
//       if (textIndex < textCodeOffsets.length) {
//         textCodeOffsets.removeAt(textIndex);
//       }
//       if (textIndex < updateTextBold.length) {
//         updateTextBold.removeAt(textIndex);
//       }
//       if (textIndex < updateTextUnderline.length) {
//         updateTextUnderline.removeAt(textIndex);
//       }
//       if (textIndex < updateTextItalic.length) {
//         updateTextItalic.removeAt(textIndex);
//       }
//       if (textIndex < updateTextFontSize.length) {
//         updateTextFontSize.removeAt(textIndex);
//       }
//       if (textIndex < updateTextAlignment.length) {
//         updateTextAlignment.removeAt(textIndex);
//       }
//       if (textIndex < selectTimeTextScanInt.length) {
//         selectTimeTextScanInt.removeAt(textIndex);
//       }
//       if (textIndex < textContainerRotations.length) {
//         textContainerRotations.removeAt(textIndex);
//       }
//       if (textIndex < updateTextWidthSize.length) {
//         updateTextWidthSize.removeAt(textIndex);
//       }
//     }
//   }
//
//   void generateSerialTextCode() {
//     setState(() {
//       startingValue.add(1);
//       selectedSerialCodeIndex = startingValue.length - 1;
//       serialBorderWidget = true;
//       showSerialContainerFlag = true;
//       serialOffsets.add(Offset(0, (startingValue.length * 5).toDouble()));
//       updateSerialBold.add(false);
//       updateSerialItalic.add(false);
//       updateSerialUnderline.add(false);
//       updateSerialAlignment.add(TextAlign.center);
//       updateSerialFontSize.add(25);
//       serialContainerRotations.add(0.0);
//       updateSerialWidthSize.add(25);
//       prefixNumber.add('');
//       suffixNumber.add('');
//       incrementNumber.add(1);
//     });
//   }
//
//   void deleteSerialTextCode(int textIndex) {
//     if (textIndex >= 0 && textIndex < startingValue.length) {
//       startingValue.removeAt(textIndex);
//       serialTextControllers.remove(textIndex);
//       serialOffsets.removeAt(textIndex);
//
//       if (textIndex < startingValue.length) {
//         startingValue.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialBold.length) {
//         updateSerialBold.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialUnderline.length) {
//         updateSerialUnderline.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialItalic.length) {
//         updateSerialItalic.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialFontSize.length) {
//         updateSerialFontSize.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialAlignment.length) {
//         updateSerialAlignment.removeAt(textIndex);
//       }
//       if (textIndex < serialContainerRotations.length) {
//         serialContainerRotations.removeAt(textIndex);
//       }
//       if (textIndex < updateSerialWidthSize.length) {
//         updateSerialWidthSize.removeAt(textIndex);
//       }
//       if (textIndex < prefixNumber.length) {
//         prefixNumber.removeAt(textIndex);
//       }
//       if (textIndex < suffixNumber.length) {
//         suffixNumber.removeAt(textIndex);
//       }
//       if (textIndex < incrementNumber.length) {
//         incrementNumber.removeAt(textIndex);
//       }
//     }
//   }
//
//   /// Multiple Table container Function
//   void generateTableCode() {
//     setState(() {
//       tableCodes.add('Table');
//       tableOffsets.add(Offset(0, (tableCodes.length * 5).toDouble()));
//       updateTableRow.add(2);
//       updateTableColumn.add(2);
//       selectedTableCodeIndex = tableCodes.length - 1;
//       tableBorderWidget = true;
//
//       // Add a single value for the new table, not a list
//       updateTableCellWidth.add(2.0);
//       columnWidths.add([50.0, 50.0]);
//       rowHeights.add([50.0, 50.0]);
//       selectedRowIndex.add(0);
//       selectedColIndex.add(0);
//
//       cellTexts.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => ''),
//       ));
//
//       tableTextAlignment.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => Alignment.centerLeft),
//       ));
//
//       tableTextBold.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
//       ));
//
//       tableTextUnderline.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
//       ));
//
//       tableTextItalic.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false),
//       ));
//
//       tableTextFontSize.add(List.generate(
//         updateTableRow[selectedTableCodeIndex],
//         (i) => List.generate(updateTableColumn[selectedTableCodeIndex], (j) => 20),
//       ));
//     });
//   }
//
//   /// For table Function
//   void addRow() {
//     setState(() {
//       rowHeights[selectedTableCodeIndex].add(50.0);
//       updateTableRow[selectedTableCodeIndex]++;
//       //Text data
//       cellTexts[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => ''));
//
//       //Text alignment
//       tableTextAlignment[selectedTableCodeIndex]
//           .add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => Alignment.centerLeft));
//
//       //Text bold
//       tableTextBold[selectedTableCodeIndex].add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));
//
//       //Text underline
//       tableTextUnderline[selectedTableCodeIndex]
//           .add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));
//
//       //Text italic
//       tableTextItalic[selectedTableCodeIndex]
//           .add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => false));
//
//       //Text font size
//       tableTextFontSize[selectedTableCodeIndex]
//           .add(List.generate(updateTableColumn[selectedTableCodeIndex], (j) => 20));
//     });
//   }
//
//   void addColumn() {
//     setState(() {
//       columnWidths[selectedTableCodeIndex].add(50);
//       updateTableColumn[selectedTableCodeIndex]++;
//       for (var i = 0; i < cellTexts[selectedTableCodeIndex].length; i++) {
//         //text data
//         cellTexts[selectedTableCodeIndex][i].add('');
//
//         //Text alignment
//         tableTextAlignment[selectedTableCodeIndex][i].add(Alignment.centerLeft);
//
//         //Text bold
//         tableTextBold[selectedTableCodeIndex][i].add(false);
//
//         //Text underline
//         tableTextUnderline[selectedTableCodeIndex][i].add(false);
//
//         // Text italic
//         tableTextItalic[selectedTableCodeIndex][i].add(false);
//
//         //Text font size
//         tableTextFontSize[selectedTableCodeIndex][i].add(20);
//       }
//     });
//   }
//
//   void removeRow() {
//     setState(() {
//       if (rowHeights[selectedTableCodeIndex].length > 1 &&
//           selectedRowIndex[selectedTableCodeIndex] < rowHeights[selectedTableCodeIndex].length) {
//         tableCellColor = false;
//         rowHeights[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//         //text data
//         cellTexts[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         //text alignment
//         tableTextAlignment[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         //text Bold
//         tableTextBold[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         //Text underline
//         tableTextUnderline[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         // Text italic
//         tableTextItalic[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         //Text font size
//         tableTextFontSize[selectedTableCodeIndex].removeAt(selectedRowIndex[selectedTableCodeIndex]);
//
//         updateTableRow[selectedTableCodeIndex]--;
//       }
//     });
//   }
//
//   void removeColumn() {
//     setState(() {
//       if (columnWidths[selectedTableCodeIndex].length > 1 &&
//           selectedColIndex[selectedTableCodeIndex] < columnWidths[selectedTableCodeIndex].length) {
//         tableCellColor = false;
//         columnWidths[selectedTableCodeIndex].removeAt(selectedColIndex[selectedTableCodeIndex]);
//         for (var i = 0; i < cellTexts[selectedTableCodeIndex].length; i++) {
//           //text data
//           cellTexts[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//
//           //text alignment
//           tableTextAlignment[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//
//           //text bold
//           tableTextBold[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//
//           //text underline
//           tableTextUnderline[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//
//           // Text italic
//           tableTextItalic[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//
//           //Text font size
//           tableTextFontSize[selectedTableCodeIndex][i].removeAt(selectedColIndex[selectedTableCodeIndex]);
//         }
//         updateTableColumn[selectedTableCodeIndex]--;
//       }
//     });
//   }
//
//   void deleteTableCode(int tableIndex) {
//     if (tableIndex >= 0 && tableIndex < tableCodes.length) {
//       setState(() {
//         tableBorderWidget = false;
//         tableCellColor = false;
//
//         tableCodes.removeAt(tableIndex);
//         tableOffsets.removeAt(tableIndex);
//
//         if (tableIndex < updateTableRow.length) {
//           updateTableRow.removeAt(tableIndex);
//         }
//
//         if (tableIndex < updateTableColumn.length) {
//           updateTableColumn.removeAt(tableIndex);
//         }
//
//         if (tableIndex < updateTableCellWidth.length) {
//           updateTableCellWidth.removeAt(tableIndex);
//         }
//
//         if (tableIndex < rowHeights.length) {
//           rowHeights.removeAt(tableIndex);
//         }
//
//         if (tableIndex < columnWidths.length) {
//           columnWidths.removeAt(tableIndex);
//         }
//
//         if (tableIndex < cellTexts.length) {
//           cellTexts.removeAt(tableIndex);
//         }
//
//         if (tableIndex < tableTextAlignment.length) {
//           tableTextAlignment.removeAt(tableIndex);
//         }
//
//         if (tableIndex < tableTextBold.length) {
//           tableTextBold.removeAt(tableIndex);
//         }
//
//         if (tableIndex < tableTextUnderline.length) {
//           tableTextUnderline.removeAt(tableIndex);
//         }
//
//         if (tableIndex < tableTextItalic.length) {
//           tableTextItalic.removeAt(tableIndex);
//         }
//
//         if (tableIndex < tableTextFontSize.length) {
//           tableTextFontSize.removeAt(tableIndex);
//         }
//
//         if (tableIndex < selectedRowIndex.length) {
//           selectedRowIndex.removeAt(tableIndex);
//         }
//
//         if (tableIndex < selectedColIndex.length) {
//           selectedColIndex.removeAt(tableIndex);
//         }
//       });
//     }
//   }
//
//   PreferredSizeWidget _buildAppBar(BuildContext context) {
//     return AppBar(
//       elevation: 0,
//       backgroundColor: const Color(0xffFFFFFF),
//       leading: IconButton(
//         onPressed: () async {
//           //await showSaveFunctionBottomDialog(context, isAdmin: Auth().isAdmin);
//           await backButton();
//         },
//         icon: const Icon(Icons.arrow_back_ios),
//         color: Colors.grey,
//       ),
//       title: Center(
//         child: Text(
//           'Create Model',
//           style: Theme.of(context).textTheme.bodyLarge!.copyWith(
//                 fontSize: 16.sp,
//               ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//       actions: [
//         /*IconButton(
//           onPressed: () {},
//           icon: Image.asset('assets/icons/undo.png'),
//           color: Colors.grey,
//         ),
//         IconButton(
//           onPressed: () {},
//           icon: Image.asset('assets/icons/info.png'),
//           color: Colors.grey,
//         ),*/
//         SizedBox(width: 60.w)
//       ],
//     );
//   }
//
//   BottomAppBar buildBottomAppBarButton(double screenWidth) {
//     return BottomAppBar(
//       child: Container(
//         width: screenWidth,
//         height: 60.h,
//         color: const Color(0xff5DBCFF).withOpacity(0.13),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             ElevatedButton(
//               onPressed: () async {
//                 setState(() {
//                   textBorderWidget = false;
//                   barcodeBorderWidget = false;
//                   qrcodeBorderWidget = false;
//                   imageBorderWidget = false;
//                   emojiIconBorderWidget = false;
//                   timeBorderWidget = false;
//                   tableBorderWidget = false;
//                   figureBorderWidget = false;
//                   serialBorderWidget = false;
//                   lineBorderWidget = false;
//                 });
//
//                 // await showSaveFunctionBottomDialog(context, isAdmin: isAdmin);
//               },
//               style: ElevatedButton.styleFrom(
//                   alignment: Alignment.center,
//                   backgroundColor: const Color(0xff004368),
//                   padding: REdgeInsets.symmetric(vertical: 11, horizontal: 50),
//                   textStyle: TextStyle(fontSize: ScreenUtil().setSp(20), fontWeight: FontWeight.bold)),
//               child: Text(AppLocalizations.of(context)!.save),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<bool> backButton() {
//     return showDialog<bool>(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           actionsPadding: REdgeInsets.only(bottom: 25),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20.0),
//           ),
//           title: Column(
//             children: [
//               Icon(
//                 Icons.warning_rounded,
//                 size: 60,
//                 color: const Color(0xff004368).withOpacity(0.8),
//               ),
//               Text(
//                 AppLocalizations.of(context)!.areYouSure,
//                 style: TextStyle(
//                   fontFamily: pMedium,
//                   fontWeight: FontWeight.w700,
//                   fontSize: 18.sp,
//                   color: Colors.black,
//                 ),
//               ),
//             ],
//           ),
//           content: Text(
//             AppLocalizations.of(context)!.lMessage,
//             textAlign: TextAlign.center,
//             style: TextStyle(fontFamily: pLight, fontSize: 15.sp),
//           ),
//           actions: [
//             Padding(
//               padding: REdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   ReusableButton(
//                       width: 115.w,
//                       height: 35.h,
//                       buttonColor: primaryBlue,
//                       text: AppLocalizations.of(context)!.discard,
//                       onPressed: () async {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const Setting(),
//                           ),
//                         );
//                         //await widgetListClean('Do not Save');
//                       }),
//                   SizedBox(
//                     width: 115.w,
//                     height: 35.h,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const Setting(),
//                           ),
//                         );
//                       },
//                       style: ButtonStyle(
//                         backgroundColor: MaterialStateProperty.all<Color>(const Color(0xff004368).withOpacity(0.1)),
//                         foregroundColor: MaterialStateProperty.all<Color>(Theme.of(context).primaryColor),
//                         elevation: MaterialStateProperty.all<double>(0),
//                       ),
//                       child: Text(
//                         AppLocalizations.of(context)!.cancel,
//                         style: TextStyle(color: primaryBlue, fontFamily: pBold, fontSize: 20.sp),
//                         maxLines: 1,
//                         softWrap: true,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           ],
//         );
//       },
//     ).then((value) => value ?? false);
//   }
// }
