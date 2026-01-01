import 'package:com.grozziie.printer/features/face_attendance_features/models/admin_model.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../models/device_model.dart';
import '../../../../provider/admin_management_provider.dart';
import '../../../../provider/employee_provider.dart';

class AdminDetailScreen extends StatefulWidget {
  final AdminModel admin;

  const AdminDetailScreen({Key? key, required this.admin}) : super(key: key);

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  final employeeApiService = EmployeeApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.adminDetails,
          style:
              TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: Consumer<AdminManagementProvider>(
        builder: (context, adminProvider, _) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Profile Picture
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // CircleAvatar(
                      //   radius: 50.r,
                      //   backgroundImage: widget.admin.photoUrl != null &&
                      //           widget.admin.photoUrl!.isNotEmpty
                      //       ? NetworkImage(widget.admin.photoUrl!)
                      //           as ImageProvider
                      //       : const AssetImage(DIcons.profile_image),
                      //   backgroundColor: Colors.grey[200],
                      // ),
                      CircleAvatar(
                        radius: 50.r,
                        backgroundColor: Colors.grey[300],
                        child: Text(
                          widget.admin.name!.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 50.sp,
                            color: DColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  // Name
                  _buildInfoRow(
                    title: AppLocalizations.of(context)!.name,
                    value: widget.admin.name ?? AppLocalizations.of(context)!.nA,
                    icon: DIcons.employeeAdmin,
                  ),

                  SizedBox(height: 12.h),

                  // Email
                  _buildInfoRow(
                    title: AppLocalizations.of(context)!.email,
                    value: widget.admin.email ?? AppLocalizations.of(context)!.na,
                    icon: DIcons.mail,
                  ),

                  SizedBox(height: 24.h),

                  // Device List Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.devices, size: 24.sp, color: DColors.primary),
                      SizedBox(width: 8.w),
                      Text(
                        AppLocalizations.of(context)!.deviceList,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.primary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // Device List
                  if (widget.admin.devices != null &&
                      widget.admin.devices!.isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.admin.devices!.length,
                      itemBuilder: (context, index) {
                        DeviceModel device = widget.admin.devices![index];
                        return _buildDeviceCard(device);
                      },
                    )
                  else
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Text(
                          AppLocalizations.of(context)!.noDevicesAvailable,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      // bottomNavigationBar: Padding(
      //   padding: EdgeInsets.all(16.sp),
      //   child: ElevatedButton(
      //     onPressed: () {
      //       _showDeleteDialog(context, widget.admin.id!);
      //     },
      //     style: ElevatedButton.styleFrom(
      //       backgroundColor: DColors.sErrorBackground,
      //       minimumSize: Size(double.infinity, 50.h),
      //       shape: RoundedRectangleBorder(
      //         borderRadius: BorderRadius.circular(8.r),
      //       ),
      //       side: BorderSide(color: Colors.red),
      //     ),
      //     child: Text(
      //       "Remove Admin",
      //       style: TextStyle(
      //         color: Colors.red,
      //         fontSize: 16.sp,
      //         fontWeight: FontWeight.bold,
      //       ),
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildInfoRow(
      {required String title, required String value, required String icon}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset(icon, width: 24.sp),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 10.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(DeviceModel device) {
    final employeeProvider =
        Provider.of<EmployeeProvider>(context, listen: false);
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Device Icon/Logo
          Container(
            width: 30.w,
            height: 30.h,
            decoration: BoxDecoration(
              color: DColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.devices_other,
              color: DColors.primary,
              size: 15.sp,
            ),
          ),

          SizedBox(width: 12.w),

          // Device Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.deviceName ?? AppLocalizations.of(context)!.unknownDevice,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: DColors.primary,
                    // fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "${AppLocalizations.of(context)!.mac}: ${device.macAddress ?? AppLocalizations.of(context)!.nA}",
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),

          // Employee Count Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.people,
                  size: 12.sp,
                  color: DColors.success,
                ),
                SizedBox(width: 4.w),
                FutureBuilder<int>(
                  future: employeeApiService
                      .getRegisteredEmployeeCount(device.macAddress!),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        height: 10.sp,
                        width: 10.sp,
                        child: CircularProgressIndicator(
                          color: DColors.success,
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Text(
                        '${AppLocalizations.of(context)!.error}',
                        style: TextStyle(fontSize: 10.sp, color: DColors.warning),
                      );
                    } else {
                      return Text(
                        "${snapshot.data}",
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.success,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}
