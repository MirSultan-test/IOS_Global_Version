import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../widgets/popUpConfirmation.dart';

class DepartmentConfirmationPage extends StatefulWidget {
  const DepartmentConfirmationPage({super.key});

  @override
  State<DepartmentConfirmationPage> createState() => _DepartmentConfirmationPageState();
}

class _DepartmentConfirmationPageState extends State<DepartmentConfirmationPage> {
  bool _isSelected = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      _isSelected = FaceLocalData.popUpConfirmationLeader;
      if(mounted) {
        setState(() {
      });
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    final double leftColumnWidth = MediaQuery.of(context).size.width * 0.42;
    final double rightColumnWidth = MediaQuery.of(context).size.width * 0.46;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${AppLocalizations.of(context)?.faceConfirmation}",
          style: TextStyle(
              fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          child: Column(
            children: [
              SizedBox(height: 20.h,),
              Row(
                children: [

                  SizedBox(
                    width: leftColumnWidth,
                    child: Text(
                      "${AppLocalizations.of(context)?.faceConfirmation}",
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
                                  _isSelected ? "${AppLocalizations.of(context)?.enabled}" : "${AppLocalizations.of(context)?.disabled}",
                                  style: TextStyle(
                                    fontSize: 12.sp,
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

              SizedBox(height: 20.h,),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${AppLocalizations.of(context)?.details}",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: DColors.fBlack,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Admin Confirmation Detail
                  _buildDetailCard(
                    icon: Icons.check_circle_outline,
                    title: "${AppLocalizations.of(context)?.faceConfirmation}",
                    subTitle: "${AppLocalizations.of(context)?.addsAnExtraLayerOfSecurity}.",
                    description: "${AppLocalizations.of(context)?.punchesClockInMustbeApprovedByLeader}.",
                    example: "${AppLocalizations.of(context)?.tipDonTEnableItUnlessAbsolutelyNecessary}.",
                    color: Colors.blue.shade50,
                    iconColor: DColors.primary,
                  ),

                  SizedBox(height: 16.h),
                  Divider(thickness: 1, color: DColors.primary.withOpacity(0.2)),

                ],
              ),

            ],

          ),
        ),
      ),
      bottomNavigationBar:  Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h,horizontal: 10.w),
        child: ElevatedButton.icon(
          onPressed: () async {
            FaceLocalData.popUpConfirmationLeader = _isSelected;

            await FaceLocalData.saveLeaderPopUpConfirmation();
            Navigator.pop(context);
          },
          // icon: Icon(Icons.save, color: Colors.white,size: 20.h,),
          label: Text(
            "${AppLocalizations.of(context)?.save}",
            style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: DColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.w),
            ),
            padding: EdgeInsets.symmetric(vertical: 10.h,horizontal: 10.w),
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
