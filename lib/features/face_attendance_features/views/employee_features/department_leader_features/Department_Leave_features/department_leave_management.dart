import 'dart:typed_data';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../models/employee.dart';
import '../../../../models/leave_application.dart';
import '../../../../models/leave_status.dart';
import '../../../../provider/leave_application_provider.dart';
import '../../../../widgets/date_picker.dart';
import '../../../../widgets/leaderDatePicker.dart';
import '../../../admin_features/device_settings_features/leave_management_features/leave_application_view_form.dart';
// adjust path as needed

class DepartmentLeaveManagement extends StatefulWidget {
  const DepartmentLeaveManagement({Key? key}) : super(key: key);

  @override
  State<DepartmentLeaveManagement> createState() =>
      _DepartmentLeaveManagementState();
}

class _DepartmentLeaveManagementState extends State<DepartmentLeaveManagement> {
  // refresh key
  final GlobalKey<RefreshIndicatorState> _refreshKey =
  GlobalKey<RefreshIndicatorState>();
  List<String> leaveTypes = ['All', 'Maternity Leave',
    'Marriage Leave',
    'Paternity Leave',
    'Sick Leave',
    'Casual Leave',
    'Earned leave',
    'Without Pay Leave',
    'Rest Leave',
    'Others'];
  @override
  void initState() {
    // TODO: implement initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshKey.currentState?.show();
    });
    super.initState();
  }
  String getLeaveTypeLanguage(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case 'All':
        return loc.all;
      case 'Maternity Leave':
        return loc.maternityLeave;
      case 'Marriage Leave':
        return loc.marriageLeave;
      case 'Paternity Leave':
        return loc.paternityLeave;
      case 'Sick Leave':
        return loc.sickLeave;
      case 'Casual Leave':
        return loc.casualLeave;
      case 'Earned leave':
        return loc.earnedLeave;
      case 'Without Pay Leave':
        return loc.withoutPayLeave;
      case 'Rest Leave':
        return loc.restLeave;
      case 'Others':
        return loc.others;
      default:
        return type; // fallback
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.leaveManagement}',
          style:
          TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
      ),
      body: Consumer2<LeaveApplicationProvider,EmployeeProvider>(
        builder: (context, provider,empProvider, child) {
          return Column(
            children: [
              SizedBox(height: 10.h,),
              leaderDatePicker(),
              SizedBox(height: 10.h,),
              // Filter Options
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: leaveTypes.map((type) {
                            final isSelected = provider.getSelectedLeaveType == type;
                            return Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: FilterChip(
                                label: Text(
                                  getLeaveTypeLanguage(context,type),
                                  // style: TextStyle(
                                  //   fontSize: 11.sp,
                                  //   color: isSelected ? Colors.white : Colors.black87,
                                  // ),
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 11.sp,
                                  color: isSelected
                                      ? DColors.primary
                                      : Colors.grey[600],
                                ),
                                selected: isSelected,
                                onSelected: (selected) async {
                                  provider.setSelectedLeaveType(type);
                                  await provider.getOnlyDepartmentsLeaves(
                                      empProvider.filterDepartment);

                                },
                                selectedColor:
                                DColors.primary.withOpacity(0.2),
                                checkmarkColor: DColors.primary,
                                side: BorderSide(
                                  color: isSelected
                                      ? DColors
                                      .primary // border for selected
                                      : DColors.primary.withOpacity(
                                      0.3), // border for unselected
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Divider(height: 1,color: DColors.primary.withOpacity(0.2),),
              Expanded(
                child: RefreshIndicator(
                  key: _refreshKey,
                  onRefresh: () async {
                    // Call your refresh logic from provider
                    await provider.getAllApplication(FaceLocalData.employeeMacId);
                    await provider.getOnlyDepartmentsLeaves(
                        empProvider.filterDepartment); // Replace with your actual method
                  },
                  child: provider.departmentWiseApplication.isEmpty
                      ? ListView(
                    physics: AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.2, // optional spacing
                      ),
                      Center(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              DIcons.empty_leave,
                              height: 200.h,
                              width: 200.w,
                            ),
                            SizedBox(height: 40.h,),
                            Text(
                              '${AppLocalizations.of(context)?.noLeavesAvailable}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                    ],
                  )
                      : ListView.builder(
                    itemCount: provider.departmentWiseApplication.length,
                    itemBuilder: (context, index) {
                      final application =
                      provider.departmentWiseApplication[index];
                      Uint8List? memoryImage = empProvider.profiles.where((e)=>e.employeeId==application.employeeId).first.imageFile ;

                      return Card(
                        margin:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 20.r,
                            backgroundImage: memoryImage != null
                                ? MemoryImage(memoryImage)
                                : AssetImage(DIcons.profile_image) as ImageProvider,
                          ),
                          title: Text(
                            application.employeeName,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          subtitle: RichText(
                            text: TextSpan(
                              style: TextStyle(fontSize: 10.sp),
                              children: [
                                TextSpan(
                                  text: '${getLeaveTypeLanguage(context, application.leaveCategory)} ',
                                  style: TextStyle(color: DColors.fBlack),
                                ),
                                TextSpan(
                                  text: '• ',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                TextSpan(
                                  text: niceTextShow(context,application.status),
                                  style: TextStyle(
                                    color: statusColor(application),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Icon(Icons.chevron_right),
                          onTap: () async {
                            List<Employee> onlyDepartmentEmployees = Provider.of<EmployeeProvider>(context,listen: false).filterDepartment;
                            final decision = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LeaveApplicationViewForm(
                                  id: application.id??1,
                                  approverName: application.approverName,
                                  employeeId: application.employeeId,
                                  description: application.description,
                                  deviceMAC: application.deviceMAC,
                                  employeeName: application.employeeName,
                                  startDate: application.startDate,
                                  endDate: application.endDate,
                                  leaveCategory: application.leaveCategory,
                                  leaveType: application.leaveType,
                                  documentUrl: application.documentUrl,
                                  fromAdmin: false,
                                  leaveApplication: application,
                                  onDecision: (isApproved) async {
                                    if (isApproved) {
                                      // Optional logic here
                                      await provider.approveApplicationFromLeader(
                                          application);
                                      await provider.getAllApplication(
                                          FaceLocalData.employeeMacId);
                                    } else {
                                      // Optional logic here
                                      provider.declineApplicationFromLeader(
                                          application);
                                      await provider.getAllApplication(
                                          FaceLocalData.employeeMacId);
                                    }
                                    await provider.getOnlyDepartmentsLeaves(
                                        onlyDepartmentEmployees,);
                                  },
                                  status: application.status,
                                ),
                              ),
                            );

                            if (decision != null) {
                              decision
                                  ? DSnackBar.successSnackBar(
                                  title: '${AppLocalizations.of(context)?.leaveApproved}')
                                  : DSnackBar.errorSnackBar(
                                  title: '${AppLocalizations.of(context)?.leaveRejected}');
                              await Future.delayed(Duration(seconds: 2));
                              _refreshKey.currentState?.show();
                            }
                            if(mounted) {
                              setState(() {});
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Color statusColor(LeaveApplication leave) {
    final LeaveStatus leaveStatus = LeaveStatusExtension.fromString(leave.status);

    switch (leaveStatus) {
      case LeaveStatus.pendingLeader:
      case LeaveStatus.pendingAdmin:
      case LeaveStatus.approvedLeader:
        return DColors.info;

      case LeaveStatus.approvedAdmin:
        return DColors.success;

      case LeaveStatus.rejectedLeader:
      case LeaveStatus.rejectedAdmin:
        return DColors.warning;

      default:
        return Colors.black;
    }
  }
  String getEmployeeType(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case 'Full-Time':
        return loc.fullTime;
      case 'Part-Time':
        return loc.partTime;
      case 'Contractual':
        return loc.contractual;
      case 'Intern':
        return loc.intern;
      default:
        return type; // fallback if unknown
    }
  }

  String getLeaveCategoryLanguage(BuildContext context, String type) {
    final loc = AppLocalizations.of(context)!;

    switch (type) {
      case "Hourly Leave":
        return loc.hourlyLeave;
      case "Full Day Leave":
        return loc.fullDayLeave;
      case "Extended Leave":
        return loc.extendedLeave;
      default:
        return type; // fallback if unknown
    }
  }

  String niceTextShow(BuildContext context, String status) {
    // Map actions to localized strings
    final actionMap = {
      'pending': AppLocalizations.of(context)!.pending,
      'approved': AppLocalizations.of(context)!.approve,
      'rejected': AppLocalizations.of(context)!.reject,
    };

    // Map roles to localized strings
    final roleMap = {
      'leader': AppLocalizations.of(context)!.leader,
      'admin': AppLocalizations.of(context)!.admin,
    };

    final parts = status.split("_"); // e.g. ["approved", "leader"]
    if (parts.length == 2) {
      final action = actionMap[parts[0]] ?? parts[0];
      final role = roleMap[parts[1]] ?? parts[1];

      return "$action ${AppLocalizations.of(context)!.by} $role";
    }

    // fallback
    return status;
  }
}
