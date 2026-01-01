import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../widgets/popUpConfirmation.dart';

class FaceManagement extends StatefulWidget {
  const FaceManagement({super.key});

  @override
  State<FaceManagement> createState() => _FaceManagementState();
}

class _FaceManagementState extends State<FaceManagement> {
  String _precision = (FaceLocalData.previous) ? "Normal" : "Precise";
  final Map<int, double> similarityMap = {
    1: 0.5,
    2: 0.525,
    3: 0.55,
    4: 0.575,
    5: 0.6,
    6: 0.625,
    7: 0.65,
    8: 0.675,
    9: 0.7,
    10: 0.725,
    11: 0.75,
    12: 0.775,
    13: 0.8,
    14: 0.825,
    15: 0.85,
    16: 0.875,
    17: 0.9,
    18: 0.925,
    19: 0.95,
    20: 0.975,
  };
  int? selectedIndex = 1;
  bool _isSelected = false;

  int doubleToInt(double value) {
    return ((value - 0.5) / 0.025).round() + 1;
  }

  @override
  void initState() {
    super.initState();
    print('face: ${FaceLocalData.similarity}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectedIndex = doubleToInt(FaceLocalData.similarity);
      _isSelected = FaceLocalData.popUpConfirmationAdmin;
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final double leftColumnWidth = MediaQuery.of(context).size.width * 0.42;
    final double rightColumnWidth = MediaQuery.of(context).size.width * 0.46;
    final Map<String, String> localized = {
      "Normal": AppLocalizations.of(context)!.normal,
      "Precise": AppLocalizations.of(context)!.preC,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.smartFaceMatch,
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Select Similarity Row
              Row(
                children: [
                  SizedBox(
                    width: leftColumnWidth,
                    child: Text(
                      '${AppLocalizations.of(context)!.selectSimilarity}',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                  SizedBox(
                    width: rightColumnWidth,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<int>(
                        isExpanded: true,
                        // value: selectedIndex,
                        hint: Text(
                          '9',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: DColors.fBlack,
                          ),
                        ),
                        items: similarityMap.keys
                            .map((index) => DropdownItem<int>(
                          value: index,
                          child: Text(
                            index.toString(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: DColors.fBlack,
                            ),
                          ),
                        ))
                            .toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedIndex = newValue;
                          });
                        },
                        buttonStyleData: ButtonStyleData(
                          height: 50.h,
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: Colors.grey.shade400),
                            color: Colors.white,
                          ),
                        ),
                        iconStyleData: IconStyleData(
                          icon: Icon(Icons.face_retouching_natural,
                              color: DColors.primary),
                          iconSize: 24,
                        ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 300,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: Colors.white,
                          ),
                          offset: const Offset(0, 0),
                          scrollbarTheme: ScrollbarThemeData(
                            radius: const Radius.circular(40),
                            thickness: MaterialStateProperty.all(6),
                            thumbVisibility: MaterialStateProperty.all(true),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // Image Precision Row
              Row(
                children: [
                  SizedBox(
                    width: leftColumnWidth,
                    child: Text(
                      AppLocalizations.of(context)!.imagePrecision,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                  SizedBox(
                    width: rightColumnWidth,
                    child: DropdownButtonFormField<String>(
                      isDense: false,
                      decoration: InputDecoration(
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 10.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: Color(0x66004368)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(9),
                          borderSide: const BorderSide(color: DColors.primary),
                        ),
                      ),
                      value: _precision,
                      onChanged: (val) {
                        setState(() {
                          _precision = val!;
                        });
                      },
                      hint: Text(
                        "${AppLocalizations.of(context)!.selectPrecision}",
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                      style: TextStyle(fontSize: 14.sp, color: Colors.black),
                      items: ["Normal", "Precise"].map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt, // always English
                          child: Text(
                            localized[opt]!,  // translated text shown
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        );
                      }).toList(),

                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // Popup Confirmation Row
              Row(
                children: [
                  SizedBox(
                    width: leftColumnWidth,
                    child: Text(
                      AppLocalizations.of(context)!.faceConfirmation,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                  SizedBox(
                    width: rightColumnWidth,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isSelected = !_isSelected;
                        });
                      },
                      child: Container(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _isSelected
                                ? DColors.primary.withOpacity(0.5)
                                : Colors.grey.shade400,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(9),
                          color: _isSelected
                              ? DColors.primary.withOpacity(0.05)
                              : Colors.white,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _isSelected
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: _isSelected
                                      ? DColors.primary
                                      : Colors.grey,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  _isSelected ? "${AppLocalizations.of(context)!.enabled}" : "${AppLocalizations.of(context)!.disabled}",
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: _isSelected
                                        ? DColors.primary
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            Transform.scale(
                              scale: 0.85,
                              child: Switch(
                                value: _isSelected,
                                onChanged: (newValue) {
                                  setState(() {
                                    _isSelected = newValue;
                                  });
                                },
                                activeColor: DColors.primary,
                                activeTrackColor: DColors.primary.withOpacity(0.4),
                                inactiveThumbColor: Colors.grey.shade400,
                                inactiveTrackColor: Colors.grey.shade200,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 30.h),

              // Details Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${AppLocalizations.of(context)!.details}",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: DColors.fBlack,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Similarity Detail
                  // _buildDetailCard(
                  //   icon: Icons.face_retouching_natural,
                  //   title: "Select Similarity",
                  //   description:
                  //   "Lower values (<9) allow loose matching, while higher values (>9) require stricter matches.",
                  //   example: "Example: Set to 9 for balanced accuracy",
                  //   color: Colors.blue.shade50,
                  //   iconColor: DColors.primary,
                  // ),
                  _buildDetailCard(
                    icon: Icons.face_retouching_natural,
                    title: "${AppLocalizations.of(context)!.selectSimilarity}",
                    subTitle: '${AppLocalizations.of(context)!.similarityDescription}.',
                    description: AppLocalizations.of(context)!.similarityDetails
                   ,
                    example: AppLocalizations.of(context)!.similarityNote,
                    color: Colors.blue.shade50,
                    iconColor: DColors.primary,
                  ),

                  Divider(thickness: 1, color: DColors.primary.withOpacity(0.2)),

                  // Image Precision Detail
                  // _buildDetailCard(
                  //   icon: Icons.security_outlined,
                  //   title: "Image Precision",
                  //   subTitle: 'This setting controls how carefully images are analyzed.',
                  //   description: "Normal: faster, standard devices.\nPrecise: more accurate, more processing.",
                  //   example: "Optional: 'Precise' for high security.",
                  //   color: Colors.blue.shade50,
                  //   iconColor: DColors.primary,
                  // ),
                  _buildDetailCard(
                    icon: Icons.security_outlined,
                    title: AppLocalizations.of(context)!.imagePrecision,
                    subTitle: AppLocalizations.of(context)!.precisionDescription,
                    description:AppLocalizations.of(context)!.precisionDetails ,
                    example: AppLocalizations.of(context)!.precisionNote,
                    color: Colors.blue.shade50,
                    iconColor: DColors.primary,
                  ),

                  Divider(thickness: 1, color: DColors.primary.withOpacity(0.2)),

                  // Admin Confirmation Detail
                  _buildDetailCard(
                    icon: Icons.check_circle_outline,
                    title: AppLocalizations.of(context)!.faceConfirmation,
                    subTitle: AppLocalizations.of(context)!.faceConfirmationDescription,
                    description: AppLocalizations.of(context)!.faceConfirmationDetails,
                    example: AppLocalizations.of(context)!.faceConfirmationNote,
                    color: Colors.blue.shade50,
                    iconColor: DColors.primary,
                  ),
                  Divider(thickness: 1, color: DColors.primary.withOpacity(0.2)),
                ],
              ),

              SizedBox(height: 30.h),

              // Save Button

            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h,horizontal: 10.w),
        child: ElevatedButton(
          onPressed: () async {
            if (_precision == 'Precise') {
              FaceLocalData.previous = false;
            } else {
              FaceLocalData.previous = true;
            }
            FaceLocalData.popUpConfirmationAdmin = _isSelected;
            FaceLocalData.similarity = similarityMap[selectedIndex]!;
            await FaceLocalData.savePrecision();
            await FaceLocalData.saveAdminPopUpConfirmation();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: DColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.w),
            ),
            padding: EdgeInsets.symmetric(vertical: 10.h,horizontal: 10.w),
          ),
          child: Text(
            AppLocalizations.of(context)!.saveConfiguration,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    String? subTitle,
    required String description,
    required String example,
    required Color color,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 24.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (subTitle != null) ...[
                SizedBox(height: 4.h),
                Text(
                  subTitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: iconColor,
                  ),
                ),
              ],
              SizedBox(height: 6.h),
              Text(
                description,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  example,
                  style: TextStyle(
                    fontSize: 9.sp,
                    fontStyle: FontStyle.italic,
                    color: iconColor.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}