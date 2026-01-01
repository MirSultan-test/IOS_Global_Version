import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/task_management_features/task_management_screen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/employee_features/department_leader_features/Department_task_features/NewTaskAsignment_departmentwise.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../provider/task_provider.dart';
import '../../../../widgets/notice_create_guide_page.dart';

class DepartmentTaskListManagement extends StatefulWidget {
  const DepartmentTaskListManagement({super.key});

  @override
  State<DepartmentTaskListManagement> createState() =>
      _DepartmentTaskListManagementState();
}

class _DepartmentTaskListManagementState
    extends State<DepartmentTaskListManagement> {
  bool _isSelectionMode = false;
  Set<int> _selectedIndices = <int>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectionMode
              ? '${_selectedIndices.length} ${AppLocalizations.of(context)?.selected}'
              : '${AppLocalizations.of(context)?.noticeManagement}',
          style:
              TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        centerTitle: true,
        leading: _isSelectionMode
            ? IconButton(
                icon: Icon(Icons.close),
                onPressed: _exitSelectionMode,
              )
            : null,
        actions: _isSelectionMode
            ? [
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed:
                      _selectedIndices.isNotEmpty ? _deleteSelectedTasks : null,
                ),
              ]
            : [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: Colors.black,
              size: 20.h,
            ),
            onPressed: () async {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>NoticeCreateGuidePage()));
            },
          ),
          SizedBox(width: 10,),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (BuildContext context, TaskProvider provider, Widget? child) {
          return RefreshIndicator(
            onRefresh: () async {
              // Add your refresh logic here
              await provider.fetchAllTasksFromServer(FaceLocalData.employeeMacId);
              await provider.getDepartmentWiseTask(
                  FaceLocalData.employeeDepartment,
                  context); // Assuming this method exists in your provider
            },
            child: Column(
              children: [
                // Select All Button (shown only in selection mode)
                if (_isSelectionMode)
                  Container(
                    width: double.infinity,
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _selectAll,
                            icon: Icon(Icons.select_all, size: 18.sp),
                            label: Text('${AppLocalizations.of(context)?.selectAll}'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              foregroundColor: DColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.sp),
                                side: BorderSide(color: DColors.primary),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _deselectAll,
                            icon: Icon(Icons.clear_all, size: 18.sp),
                            label: Text('${AppLocalizations.of(context)?.deselectAll}'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.withOpacity(0.1),
                              foregroundColor: Colors.grey[700],
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.sp),
                                side: BorderSide(color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: provider.departmentWiseTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                '${AppLocalizations.of(context)?.noNotices}',
                                style:
                                    TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.all(16.sp),
                          itemCount: provider.departmentWiseTasks.length,
                          separatorBuilder: (context, index) => SizedBox(
                            height: 10.h,
                          ),
                          itemBuilder: (context, index) {
                            final isSelected = _selectedIndices.contains(index);

                            return InkWell(
                              onTap: () {
                                if (_isSelectionMode) {
                                  _toggleSelection(index);
                                } else {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              TaskManagementScreen(
                                                  index: index,
                                                  task: provider
                                                          .departmentWiseTasks[
                                                      index])));
                                }
                              },
                              onLongPress: () {
                                if (!_isSelectionMode) {
                                  setState(() {
                                    _isSelectionMode = true;
                                    _selectedIndices.add(index);
                                  });
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 15.h),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      width: isSelected ? 2.sp : 1.sp,
                                      color: isSelected
                                          ? DColors.primary
                                          : getStatusColor(provider
                                                  .departmentWiseTasks[index]
                                                  .status ??
                                              "${AppLocalizations.of(context)?.nA}")),
                                  borderRadius: BorderRadius.circular(6),
                                  color: isSelected
                                      ? DColors.primary.withOpacity(0.1)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    // Checkbox for selection mode
                                    if (_isSelectionMode)
                                      Container(
                                        margin: EdgeInsets.only(right: 10.w),
                                        child: Checkbox(
                                          value: isSelected,
                                          onChanged: (bool? value) {
                                            _toggleSelection(index);
                                          },
                                          activeColor: DColors.primary,
                                        ),
                                      ),

                                    Expanded(
                                      child: TaskListItem(
                                          title: provider
                                                  .departmentWiseTasks[index]
                                                  .title ??
                                              "${AppLocalizations.of(context)?.nA}",
                                          count: numberOfEmployees(provider
                                              .departmentWiseTasks[index]
                                              .employeeId),
                                          status: provider
                                                  .departmentWiseTasks[index]
                                                  .status ??
                                              "${AppLocalizations.of(context)?.done}"),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  height: 50.h,
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NewtaskasignmentDepartmentwise()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.sp),
                      ),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)?.sendNotice}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toggleSelection(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
        if (_selectedIndices.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  void _selectAll() {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    setState(() {
      _selectedIndices = Set<int>.from(
          List.generate(provider.departmentWiseTasks.length, (index) => index));
    });
  }

  void _deselectAll() {
    setState(() {
      _selectedIndices.clear();
      _isSelectionMode = false;
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIndices.clear();
    });
  }

  Future<void> _deleteSelectedTasks() async {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade50,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          DIcons.sure,
                          height: 50.sp,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${AppLocalizations.of(context)?.areYouSure}?',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: DColors.black,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${AppLocalizations.of(context)?.doYouWantToDeleteThisEmployeeFromOvertime}?',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: DColors.black.withOpacity(0.4),
                          ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Delete button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    setState(() => isLoading = true);
                                    final provider = Provider.of<TaskProvider>(
                                        context,
                                        listen: false);

                                    List<int> needToRemove = _selectedIndices
                                        .map((i) =>
                                            provider.departmentWiseTasks[i].id!)
                                        .toList();

                                    for (int id in needToRemove) {
                                      await provider.removeTask(
                                          id, FaceLocalData.employeeMacId);
                                    }

                                    Navigator.of(context).pop();
                                    _exitSelectionMode();

                                    DSnackBar.successSnackBar(
                                        title:
                                            '${_selectedIndices.length} ${AppLocalizations.of(context)?.remove}');
                                  },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                :  Text('${AppLocalizations.of(context)?.remove}'),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              foregroundColor: DColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child:  Text('${AppLocalizations.of(context)?.cancel}'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String getStatusAsset(String status) {
    switch (status) {
      case 'pending':
        return DIcons.working;
      case 'delay':
        return DIcons.delay;
      case 'done':
        return DIcons.done;
      default:
        return 'assets/icons/unknown.png'; // fallback asset
    }
  }

  Widget TaskListItem(
      {required String title, required int count, required String status}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        SvgPicture.asset(
          getStatusAsset(status),
          height: 20.h,
        ),
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
        ),
        Spacer(),
        Text(
          "$count ${AppLocalizations.of(context)?.persons}",
          style: TextStyle(
              fontSize: 12.sp, color: DColors.primary.withOpacity(0.6)),
        ),
        if (!_isSelectionMode)
          Icon(
            Icons.keyboard_arrow_right,
            color: Colors.grey,
          ),
      ],
    );
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'done':
        return Colors.green;
      case 'delay':
        return Colors.red;
      case 'pending':
        return DColors.primary.withOpacity(0.6);
      default:
        return Colors.grey; // fallback color
    }
  }

  int numberOfEmployees(String? employeeIdsString) {
    // Step 1: Clean the string to extract individual IDs
    employeeIdsString = employeeIdsString
        ?.replaceAll("[", "")
        .replaceAll("]", "")
        .replaceAll("'", "")
        .trim();

    // Step 2: Split into a list
    List<String>? idList =
        employeeIdsString?.split(',').map((e) => e.trim()).toList();

    return idList == null ? 0 : idList.length;
  }
}
