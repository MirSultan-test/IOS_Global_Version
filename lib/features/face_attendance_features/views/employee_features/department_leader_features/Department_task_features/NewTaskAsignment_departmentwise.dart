import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/employee.dart';
import '../../../../models/task_model.dart';
import '../../../../provider/employee_side_leave_provider.dart';
import '../../../../provider/task_provider.dart';
import '../../../../services/admin_login_service.dart';
import '../../../../widgets/notice_create_guide_page.dart';

class NewtaskasignmentDepartmentwise extends StatefulWidget {
  TaskModel? task;
  int? index;

  NewtaskasignmentDepartmentwise({this.task, this.index});

  @override
  _NewtaskasignmentDepartmentwiseState createState() =>
      _NewtaskasignmentDepartmentwiseState();
}

class _NewtaskasignmentDepartmentwiseState
    extends State<NewtaskasignmentDepartmentwise> {
  bool isUploading = false;
  final adminApiService = AdminLoginService();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  String? selectedEmployeeId;
  String? uploadedFileUrl;
  String? selectedStatus;

  DateTime _selectedDueDate = DateTime.now();
  PlatformFile? selectedFile;
  List<Employee> selectedEmployees = [];

  @override
  void initState() {
    super.initState();
    _initFile();

    // Set default due date to today + 3 days
    _selectedDueDate = DateTime.now().add(const Duration(days: 3));
    _dueDateController.text =
        DateFormat('dd MMMM yyyy').format(_selectedDueDate!);

    if (widget.task != null) {
      _titleController.text = widget.task?.title ?? '';
      _descriptionController.text = widget.task?.taskDescription ?? '';

      // Set due date from task if available
      if (widget.task?.lastDate != null) {
        _selectedDueDate = widget.task!.lastDate!;
        _dueDateController.text =
            DateFormat('dd MMMM yyyy').format(_selectedDueDate!);
      }

      // Assign employee if you want to prefill the assigned employee (optional)
      if (widget.task?.employeeId != null) {
        List<int> actualIds =
            List<int>.from(jsonDecode(widget.task!.employeeId!));
        List<String> employeeIdStrings =
            actualIds.map((e) => e.toString()).toList();

        List<Employee> allEmployees =
            Provider.of<EmployeeProvider>(context, listen: false).department;

// Filter and collect matching employees
        selectedEmployees = allEmployees
            .where(
                (employee) => employeeIdStrings.contains(employee.employeeId))
            .toList();
      }

      // Set status if needed
      if (widget.task?.status != null) {
        selectedStatus = widget.task!.status!;
      }
    }
  }

  void _initFile() async {
    if (widget.task?.documentUrl != null) {
      final file = await adminApiService
          .downloadAndPrepareFile(widget.task!.documentUrl!);
      if (file != null) {
        setState(() {
          selectedFile = file;
        });
      }
      uploadedFileUrl = widget.task?.documentUrl;
    }
  }

  @override
  Widget build(BuildContext context) {
    TaskProvider taskProvider = Provider.of<TaskProvider>(context);
    List<Employee> allEmployees =
        Provider.of<EmployeeProvider>(context, listen: false).department;
    // print('length: ${allEmployees.length}');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)?.createNotice}',
          style: TextStyle(
            color: Colors.black.withOpacity(0.6),
            fontSize: 20.sp,
          ),
        ),
        actions: [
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
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Due Date Picker
              // Text(
              //   "Notice Deadline",
              //   style: TextStyle(
              //     fontSize: 14.sp,
              //     fontWeight: FontWeight.w600,
              //     color: DColors.primary,
              //   ),
              // ),
              // SizedBox(height: 8),
              // GestureDetector(
              //   onTap: () async {
              //     final DateTime? picked = await showDatePicker(
              //       context: context,
              //       initialDate: _selectedDueDate ?? DateTime.now(),
              //       firstDate: DateTime.now(),
              //       lastDate: DateTime.now().add(const Duration(days: 365)),
              //       builder: (context, child) {
              //         return Theme(
              //           data: Theme.of(context).copyWith(
              //             colorScheme: ColorScheme.light(
              //               primary: DColors.primary,
              //               onPrimary: Colors.white,
              //               onSurface: Colors.black,
              //             ),
              //           ),
              //           child: child!,
              //         );
              //       },
              //     );
              //
              //     if (picked != null) {
              //       setState(() {
              //         _selectedDueDate = picked;
              //         _dueDateController.text =
              //             DateFormat('dd MMMM yyyy').format(picked);
              //       });
              //     }
              //   },
              //   child: Container(
              //     decoration: BoxDecoration(
              //       border: Border.all(color: const Color(0xFFD6E6F0)),
              //       borderRadius: BorderRadius.circular(4),
              //     ),
              //     child: ListTile(
              //       title: Text(
              //         _dueDateController.text,
              //         style: TextStyle(fontSize: 12.sp, color: Colors.grey),
              //       ),
              //       contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              //       trailing: SvgPicture.asset(
              //         DIcons.calender_attendance,
              //         width: 20.sp,
              //       ),
              //       dense: true,
              //     ),
              //   ),
              // ),


              if (widget.task == null)
                Text(
                  "${AppLocalizations.of(context)?.selectedEmployeeID}",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: DColors.primary,
                  ),
                ),
              if (widget.task == null) SizedBox(height: 8),
              if (widget.task == null)
                TypeAheadField<Employee>(
                  controller: _searchController,
                  suggestionsCallback: (pattern) async {
                    return Future.value(
                      allEmployees
                          .where(
                            (e) =>
                                e.name!.split("<").first.toLowerCase().contains(
                                      pattern.toLowerCase(),
                                    ) ||
                                e.contactEmail.toString().split("|").last.contains(pattern),
                          )
                          .toList(),
                    );
                  },
                  builder: (context, controller, focusNode) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        hintText: '${AppLocalizations.of(context)?.searchByIdOrName}',
                        suffixIcon: Icon(Icons.search),
                        hintStyle:
                            TextStyle(fontSize: 12.sp, color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFD6E6F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: DColors.primary,
                            width: 1,
                          ),
                        ),
                      ),
                    );
                  },
                  itemBuilder: (context, Employee suggestion) {
                    final alreadySelected = selectedEmployees.contains(
                      suggestion,
                    );
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: MemoryImage(suggestion.imageFile!),
                      ),
                      title: Text(
                        '${suggestion.name?.split("<").first}  ${suggestion.contactEmail.split("|").length>1?suggestion.contactEmail.split("|").last:""}',
                        style:
                            TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                      ),
                      trailing: alreadySelected
                          ? Icon(Icons.check_circle, color: DColors.primary)
                          : null,
                    );
                  },
                  onSelected: (Employee value) {
                    if (!selectedEmployees.contains(value)) {
                      setState(() {
                        selectedEmployees.add(value);
                      });
                    }
                    _searchController.clear();
                  },
                ),
              if (widget.task == null) SizedBox(height: 16),
              Text(
                (widget.task != null) ? "${AppLocalizations.of(context)?.selectedOnes}" : "${AppLocalizations.of(context)?.selectedEmployeeID}",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: DColors.primary,
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: selectedEmployees.map((employee) {
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: MemoryImage(employee.imageFile!),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedEmployees.remove(employee);
                          });
                        },
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: DColors.primary,
                          child: Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              SizedBox(height: 24),
              Text(
                '${AppLocalizations.of(context)?.title}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                style: TextStyle(
                  fontSize: 12.sp,
                ),
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: '${AppLocalizations.of(context)?.noticeTile}',
                  hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFFD6E6F0),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: DColors.primary,
                      width: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${AppLocalizations.of(context)?.description}',
                style: TextStyle(
                  color: DColors.primary,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 5,
                style: TextStyle(
                  fontSize: 12.sp,
                ),
                decoration: InputDecoration(
                  hintText: '${AppLocalizations.of(context)?.describeYourProblems}',
                  hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFFD6E6F0),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: DColors.primary,
                      width: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // File Picker
              Text(
                '${AppLocalizations.of(context)?.attachDocument}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  if (selectedFile != null) {
                    if (selectedFile!.path != null) {
                      OpenFile.open(selectedFile!.path);
                    } else {
                      OpenFile.open(widget.task?.documentUrl);
                    }
                  } else {
                    FilePickerResult? result =
                        await FilePicker.platform.pickFiles(
                      type: FileType.any,
                    );

                    if (result != null && result.files.isNotEmpty) {
                      setState(() {
                        selectedFile = result.files.first;
                        isUploading = true; // Start loading
                      });

                      final file = result.files.first;
                      final fileSize = file.size; // in bytes
                      final fileSizeInMB = fileSize / (1024 * 1024);

                      print("Picked file: ${file.name}");
                      print("Size: ${fileSizeInMB.toStringAsFixed(2)} MB");


                      if (fileSize > 1 * 1024 * 1024) {
                        DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.fileSizeShouldBeLessThan1MB}');
                        setState(() {
                          selectedFile = null;
                          isUploading = false; // Start loading
                        });
                        return;
                      }

                      print('path: ${selectedFile!.path!}');
                      final esProvider = Provider.of<EmployeeSideLeaveProvider>(
                          context,
                          listen: false);

                      final String? uploadedUrl = await esProvider
                          .uploadingfile(File(selectedFile!.path!));

                      setState(() {
                        isUploading = false; // Stop loading
                      });

                      if (uploadedUrl != null) {
                        print("File uploaded to: $uploadedUrl");
                        setState(() {
                          uploadedFileUrl = uploadedUrl;
                        });
                      } else {
                        print("Failed to upload file.");
                      }
                    }
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD6E6F0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          selectedFile?.name ?? "${AppLocalizations.of(context)?.chooseFile}",
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        child: Icon(
                          selectedFile != null
                              ? Icons.file_present
                              : Icons.attach_file,
                          color: DColors.primary,
                          size: 20.h,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Display selected file info if available
              if (selectedFile != null)
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.file_present,
                        color: DColors.primary,
                        size: 20.h,
                      ),
                      SizedBox(width: 20.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedFile!.name,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (selectedFile!.size > 0)
                              Text(
                                '${(selectedFile!.size / 1024).toStringAsFixed(1)} KB',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 16),
                        onPressed: () {
                          setState(() {
                            selectedFile = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Reject Button
            Expanded(
              child: OutlinedButton(
                onPressed: () {

                  String  macId = FaceLocalData.employeeMacId;

                  if (widget.index != null) {
                    taskProvider.removeTask(widget.task!.id!, macId);
                  }
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: BorderSide(color: DColors.primary, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  widget.task != null ? '${AppLocalizations.of(context)?.remove}' : '${AppLocalizations.of(context)?.cancel}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: DColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 18.w),
            // Approve Button
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  String macId = FaceLocalData.employeeMacId;
                  if (macId.isEmpty) {
                    macId = FaceLocalData.employeeId;
                  }

                  FocusScope.of(context).unfocus();

                  showloading();
                  await Future.delayed(Duration(seconds: 2));

                  print("dateTesting:${_selectedDueDate}");

                  final newTask = {
                    "lastDate": _selectedDueDate,
                    "title": _titleController.text,
                    "taskDescription": _descriptionController.text,
                    "documentUrl": uploadedFileUrl,
                    "deviceMAC": macId,
                    "employeeId": selectedEmployees
                        .map((e) => e.employeeId)
                        .toList()
                        .toString(),
                    "status": "pending"
                  };

                  if (widget.task == null) {
                    taskProvider.addTask(TaskModel.fromMap(newTask), macId);
                    setState(() {
                      _titleController.clear();
                      _descriptionController.clear();
                      selectedEmployees.clear();
                      selectedFile = null;
                    });
                    Navigator.pop(context);
                    Navigator.pop(context);
                  } else {
                    final newTask = {
                      "lastDate": _selectedDueDate,
                      "title": _titleController.text,
                      "taskDescription": _descriptionController.text,
                      "documentUrl": uploadedFileUrl,
                      "deviceMAC": macId,
                      "employeeId": selectedEmployees
                          .map((e) => e.employeeId)
                          .toList()
                          .toString(),
                      "status": "pending"
                    };
                    newTask['id'] = widget.task?.id!;
                    taskProvider.updateTask(TaskModel.fromMap(newTask), macId);
                    Navigator.pop(context);
                  }

                  showSuccessPopup(context);
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  side: BorderSide(width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  (widget.task != null) ? "${AppLocalizations.of(context)?.edit}" : '${AppLocalizations.of(context)?.giveNotice}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showloading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
  }

  void showSuccessPopup(BuildContext context) {
    DSnackBar.successSnackBar(
        title: widget.task == null ? "${AppLocalizations.of(context)?.newNoticeAddedSuccessfully}" : "${AppLocalizations.of(context)?.addedSuccessfully}");
  }
}
