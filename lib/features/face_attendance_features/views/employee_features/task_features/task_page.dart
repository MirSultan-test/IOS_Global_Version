import 'dart:async';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/task_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/constants/icon_string.dart';
import '../../../database/currentEmployeeattendance_database.dart';
import '../../../localData/face_localdata.dart';
import '../../../models/attendance_model.dart';
import '../../../models/task_model.dart';
import '../../../provider/employee_attendance_provider.dart';
import '../../../services/admin_login_service.dart';
import '../../../services/employee_api_service.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({Key? key}) : super(key: key);

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> with SingleTickerProviderStateMixin {
  final adminApiService = AdminLoginService();
  final employeeApiService = EmployeeApiService();
  final allEmployeeattendanceDatabase = AllAttendanceDatabase();
  Timer? _timer;
  late AnimationController _fabAnimationController;
  final GlobalKey<RefreshIndicatorState> refreshKey =
  GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshKey.currentState?.show();
      _fabAnimationController.forward();
    });
  }

  Future<void> pushDoneAttendancesToApi() async {
    List<AttendanceModel> all_Attendance = await allEmployeeattendanceDatabase
        .getAllAttendance(macId: FaceLocalData.employeeMacId);
    final doneList = all_Attendance.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      debugPrint('ClickFaceEmployee:No punch Data');
      return;
    }

    debugPrint('Total complete records to sync: ${doneList.length}');

    for (var attendance in doneList) {
      try {
        final empId = attendance.empId;
        final date = dateToString(attendance.date);
        final macId = attendance.macId!;

        int code = await employeeApiService.punchAttendancetoAPI(
          empId: empId,
          date: date,
          macId: macId,
          checkIn: attendance.checkIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        );
        if (code != 200) {
          return;
        }

        await changethestatustoSynced(empId, macId, date);
      } catch (e) {
        print('ClickFaceEmployee:Error');
        return;
      }
    }

    debugPrint('ClickFaceEmployee:Pushed');
  }

  Future<void> changethestatustoSynced(
      String empId, String macId, String date) async {
    await allEmployeeattendanceDatabase.changethestatustoSynced(
        empId: empId, date: date, macId: macId);
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _showTaskDetails(TaskModel taskModel) {
    bool isOpening = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: EdgeInsets.only(top: 12.h),
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: DColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.notifications_active_rounded,
                            color: DColors.primary,
                            size: 24.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            '${AppLocalizations.of(context)?.noticeDetails}',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close_rounded),
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),

                  Divider(height: 1, color: Colors.grey.shade200),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildModernDetailSection(
                            icon: Icons.title_rounded,
                            title: "${AppLocalizations.of(context)?.title}",
                            value: taskModel.title ?? "${AppLocalizations.of(context)?.nA}",
                          ),
                          SizedBox(height: 20.h),
                          _buildModernDetailSection(
                            icon: Icons.description_rounded,
                            title: "${AppLocalizations.of(context)?.description}",
                            value: taskModel.taskDescription ?? "${AppLocalizations.of(context)?.nA}",
                          ),
                          if (taskModel.documentUrl != null &&
                              taskModel.documentUrl!.isNotEmpty) ...[
                            SizedBox(height: 24.h),
                            _buildDocumentButton(isOpening, setState, taskModel),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModernDetailSection({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.sp, color: DColors.primary),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentButton(
      bool isOpening, StateSetter setState, TaskModel taskModel) {
    return InkWell(
      onTap: isOpening
          ? null
          : () async {
        setState(() => isOpening = true);
        final PlatformFile? file = await adminApiService
            .downloadAndPrepareFile(taskModel.documentUrl!);

        setState(() => isOpening = false);
        if (file != null && file.path != null) {
          await OpenFile.open(file.path!);
        } else {
          DSnackBar.informationSnackBar(
              title: '${AppLocalizations.of(context)?.somethingWentWrong}.');
        }
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [DColors.primary, DColors.primary.withOpacity(0.8)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: DColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_drive_file_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),
            Text(
              isOpening ? '${AppLocalizations.of(context)?.openingDocument}...' : '${AppLocalizations.of(context)?.viewDocument}',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (isOpening) ...[
              SizedBox(width: 12.w),
              SizedBox(
                width: 16.w,
                height: 16.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (BuildContext context, TaskProvider value, Widget? child) {
        return Scaffold(
          // backgroundColor: Colors.grey.shade50,
          appBar: AppBar(
            // elevation: 0,
            backgroundColor: Colors.white,
            title: Text(
              '${AppLocalizations.of(context)?.noticeBoard}',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            centerTitle: true,
            // bottom: PreferredSize(
            //   preferredSize: Size.fromHeight(1),
            //   child: Container(
            //     color: Colors.grey.shade200,
            //     height: 1,
            //   ),
            // ),
          ),
          body: RefreshIndicator(
            key: refreshKey,
            color: DColors.primary,
            backgroundColor: Colors.white,
            onRefresh: () async {
              print('heyRefreshOne');
              await value.fetchAllTasksFromServer(FaceLocalData.employeeMacId);
              await value.fetchTasksForEmployee(FaceLocalData.employeeId);
            },
            child: value.employeeTasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              itemCount: value.employeeTasks.length,
              itemBuilder: (context, index) {
                return TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + (index * 50)),
                  curve: Curves.easeOutCubic,
                  builder: (context, double value, child) {
                    return Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: Opacity(
                        opacity: value,
                        child: child,
                      ),
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: TaskItem(
                      taskModel: value.employeeTasks[index],
                      onTap: () {
                        _showTaskDetails(value.employeeTasks[index]);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.grey.shade200,
                  //     blurRadius: 20,
                  //     offset: Offset(0, 10),
                  //   ),
                  // ],
                ),
                child: SvgPicture.asset(
                  DIcons.empty_task,
                  height: 120.h,
                  width: 120.w,
                ),
              ),
              SizedBox(height: 32.h),
              Text(
                '${AppLocalizations.of(context)?.noNoticeYet}',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: DColors.fBlack,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${AppLocalizations.of(context)?.pullDownToRefreshAndCheckForNewNotice}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TaskItem extends StatelessWidget {
  final TaskModel taskModel;
  final VoidCallback onTap;

  const TaskItem({
    Key? key,
    required this.taskModel,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    DColors.primary.withOpacity(0.1),
                    DColors.primary.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: DColors.primary,
                size: 24.sp,
              ),
            ),

            SizedBox(width: 16.w),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    taskModel.title ?? "${AppLocalizations.of(context)?.nA}",
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (taskModel.taskDescription != null &&
                      taskModel.taskDescription!.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      taskModel.taskDescription!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(width: 12.w),

            // Arrow indicator
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}