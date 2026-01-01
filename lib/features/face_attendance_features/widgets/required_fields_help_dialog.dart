import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/constants/colors.dart';
import '../../../utility/constants/icon_string.dart';

class RequiredFieldsHelpDialog extends StatefulWidget {
  const RequiredFieldsHelpDialog({Key? key}) : super(key: key);

  @override
  State<RequiredFieldsHelpDialog> createState() => _RequiredFieldsHelpDialogState();
}

class _RequiredFieldsHelpDialogState extends State<RequiredFieldsHelpDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: DColors.primary,
                    size: 20.h,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AppLocalizations.of(context)!.requirements,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: DColors.fBlack,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            // Photo Background Visual Guide - TOP
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [DColors.grey.withOpacity(0.1), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: DColors.primary.withOpacity(0.2),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  // Wrong example - with X
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.3),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: DColors.primary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Icon(
                          Icons.cancel,
                          color: DColors.error,
                          size: 24,
                        ),
                        SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.coloredBG,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: DColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Divider
                  Container(
                    height: 80,
                    width: 1,
                    color: Colors.grey.shade300,
                    margin: EdgeInsets.symmetric(horizontal: 8),
                  ),

                  // Correct example - with checkmark
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: DColors.primary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Icon(
                          Icons.check_circle,
                          color: DColors.success,
                          size: 24,
                        ),
                        SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.whiteBG,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: DColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Instruction text as a note
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: DColors.primary.withOpacity(0.1),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(DIcons.employeeAdmin, height: 10.sp, color: DColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.pictureRequirement,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: DColors.fBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.only(left: 10.sp + 10), // Align with title text
                    child: Text(
                      AppLocalizations.of(context)!.pleaseUseAWhiteBackgroundAndEnsureProperLighting,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Required fields explanation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: DColors.primary.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    child: const Text(
                      '*',
                      style: TextStyle(
                        fontSize: 20,
                        color: Color(0xFFC90033),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)?.requiredFields}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: DColors.fBlack,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${AppLocalizations.of(context)?.requireDetails}.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Optional fields explanation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    child: SizedBox(width: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)?.optionalFields}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: DColors.fBlack,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${AppLocalizations.of(context)?.optionalFieldsDetails}.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // OK Button - Full width
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  FaceLocalData.needToShowToast = false;
                  FaceLocalData.saveNeedToShowToast();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '${AppLocalizations.of(context)?.gotIt}!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}