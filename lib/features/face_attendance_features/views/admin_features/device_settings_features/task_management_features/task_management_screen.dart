import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/notice_create_guide_page.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:image_picker/image_picker.dart';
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
import '../../../../widgets/filecompression_helper.dart';

class TaskManagementScreen extends StatefulWidget {
  TaskModel? task;
  int? index;

  TaskManagementScreen({this.task, this.index});

  @override
  _TaskManagementScreenState createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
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
            Provider.of<EmployeeProvider>(context, listen: false).profiles;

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
          print('selectedfile: ${selectedFile!.path!}');
        });
      }
      uploadedFileUrl = widget.task?.documentUrl;
    }
  }

  @override
  Widget build(BuildContext context) {
    TaskProvider taskProvider = Provider.of<TaskProvider>(context);
    List<Employee> allEmployees =
        Provider.of<EmployeeProvider>(context, listen: false).profiles;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${AppLocalizations.of(context)!.noticeManagement}',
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NoticeCreateGuidePage()),
              );
            },
          ),
          SizedBox(width: 10),
        ],
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.task == null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${AppLocalizations.of(context)!.selectEmployees}",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.primary,
                      ),
                    ),
                    // Select All Button
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          if (selectedEmployees.length == allEmployees.length) {
                            // Deselect all
                            selectedEmployees.clear();
                          } else {
                            // Select all
                            selectedEmployees = List.from(allEmployees);
                          }
                        });
                      },
                      icon: Icon(
                        selectedEmployees.length == allEmployees.length
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: DColors.primary,
                        size: 20,
                      ),
                      label: Text(
                        selectedEmployees.length == allEmployees.length
                            ? '${AppLocalizations.of(context)!.deselectAll}'
                            : '${AppLocalizations.of(context)!.selectAll}',
                        style: TextStyle(
                          color: DColors.primary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                // Search Field with Dropdown for Multi-Select
                TypeAheadField<Employee>(
                  controller: _searchController,
                  suggestionsCallback: (pattern) async {
                    if (pattern.isEmpty) {
                      return allEmployees;
                    }
                    return Future.value(
                      allEmployees
                          .where(
                            (e) =>
                        e.name!.split("<").first.toLowerCase().contains(
                          pattern.toLowerCase(),
                        ) ||
                            e.employeeId.contains(pattern) ||
                            e.contactEmail.contains(pattern),
                      )
                          .toList(),
                    );
                  },
                  builder: (context, controller, focusNode) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        hintText: '${AppLocalizations.of(context)!.searchByIdOrName}',
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (selectedEmployees.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: DColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${selectedEmployees.length}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            SizedBox(width: 8),
                            Icon(Icons.search),
                            SizedBox(width: 8),
                          ],
                        ),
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
                    );
                  },
                  itemBuilder: (context, Employee suggestion) {
                    final alreadySelected = selectedEmployees.contains(suggestion);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: MemoryImage(suggestion.imageFile!),
                      ),
                      title: Text(
                        '${suggestion.name?.split("<").first}  ${suggestion.contactEmail.toString().split('|').length > 1 ? suggestion.contactEmail.toString().split('|').last : ""}',
                        style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
                      ),
                      trailing: Checkbox(
                        value: alreadySelected,
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              if (!selectedEmployees.contains(suggestion)) {
                                selectedEmployees.add(suggestion);
                              }
                            } else {
                              selectedEmployees.remove(suggestion);
                            }
                          });
                        },
                        activeColor: DColors.primary,
                      ),
                    );
                  },
                  onSelected: (Employee value) {
                    setState(() {
                      if (selectedEmployees.contains(value)) {
                        selectedEmployees.remove(value);
                      } else {
                        selectedEmployees.add(value);
                      }
                    });
                    // Don't clear the search to allow multiple selections
                    // _searchController.clear();
                  },
                ),
                SizedBox(height: 16),
              ],

              Text(
                (widget.task != null) ? "${AppLocalizations.of(context)!.selectedOnes}" : "${AppLocalizations.of(context)!.selectedEmployees}",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: DColors.primary,
                ),
              ),
              SizedBox(height: 8),
              selectedEmployees.isEmpty
                  ? Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${AppLocalizations.of(context)!.noEmployeesSelected}',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              )
                  : Wrap(
                spacing: 8,
                runSpacing: 8,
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

              // Rest of your form fields...
              Text(
                '${AppLocalizations.of(context)!.title}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                style: TextStyle(fontSize: 12.sp),
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: '${AppLocalizations.of(context)!.messageTitle}',
                  hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFD6E6F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: DColors.primary, width: 1),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                '${AppLocalizations.of(context)!.description}',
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
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: '${AppLocalizations.of(context)!.describeYourProblems}',
                  hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFD6E6F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: DColors.primary, width: 1),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // File Picker section (keeping your existing code)
              Text(
                '${AppLocalizations.of(context)!.attachDocument}',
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
                    }
                  } else {
                    _showFileSourceOptions(context);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD6E6F0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      isUploading
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Expanded(
                        child: Text(
                          selectedFile?.name ?? "${AppLocalizations.of(context)!.chooseFile}",
                          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(5),
                        child: Icon(
                          selectedFile != null ? Icons.file_present : Icons.attach_file,
                          color: DColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              if (selectedFile != null) ...[
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.file_present, color: DColors.primary),
                      SizedBox(width: 8),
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
                if (selectedFile!.path != null && _isImageFile(selectedFile!.name))
                  GestureDetector(
                    onTap: () {
                      _showImagePreview(context, selectedFile!.path!);
                    },
                    child: Container(
                      margin: EdgeInsets.only(top: 8),
                      height: 400,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          children: [
                            Image.file(
                              File(selectedFile!.path!),
                              width: 250.w,
                              height: 400.h,
                              fit: BoxFit.contain,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Icon(
                                  Icons.zoom_in,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  String macId = FaceLocalData.adminMacId;
                  if (macId.isEmpty) {
                    macId = FaceLocalData.employeeMacId;
                  }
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
                  widget.task != null ? '${AppLocalizations.of(context)!.removeMessage}' : '${AppLocalizations.of(context)!.cancel}',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: DColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 18.w),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  if(selectedEmployees.isEmpty)
                  {
                    DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.selectEmployees}');
                    return;
                  }
                  String macId = FaceLocalData.adminMacId;
                  if (macId.isEmpty) {
                    macId = FaceLocalData.employeeId;
                  }

                  FocusScope.of(context).unfocus();
                  showloading();
                  await Future.delayed(Duration(seconds: 2));

                  final newTask = {
                    "lastDate": _selectedDueDate,
                    "title": _titleController.text,
                    "taskDescription": _descriptionController.text,
                    "documentUrl": uploadedFileUrl,
                    "deviceMac": macId,
                    "employeeId": selectedEmployees
                        .map((e) => e.employeeId)
                        .toList()
                        .toString(),
                    "status": "pending"
                  };

                  if (widget.task == null) {
                    try {
                      await taskProvider.addTask(TaskModel.fromMap(newTask), macId);
                      final List<String> selectedEmployeeIds =
                      selectedEmployees.map((e) => e.employeeId).toList();
                      await SendTaskNotificationToEmployees(selectedEmployeeIds, false);
                      setState(() {
                        _titleController.clear();
                        _descriptionController.clear();
                        selectedEmployees.clear();
                        selectedFile = null;
                      });
                      Navigator.pop(context);
                      Navigator.pop(context);
                    } catch (e) {
                      Navigator.pop(context);
                      DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.somethingWentWrong}");
                    }
                  } else {
                    newTask['id'] = widget.task?.id!;
                    print('Updated Task: $newTask');
                    await taskProvider.updateTask(TaskModel.fromMap(newTask), macId);
                    final List<String> selectedEmployeeIds =
                    selectedEmployees.map((e) => e.employeeId).toList();
                    await SendTaskNotificationToEmployees(selectedEmployeeIds, true);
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
                  (widget.task != null) ? "${AppLocalizations.of(context)!.update}" : '${AppLocalizations.of(context)!.sendNotice}',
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

  // Add this method to check if file is an image
  bool _isImageFile(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic', 'heif'].contains(extension);
  }

  void _showImagePreview(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 20,
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.pop(context),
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
        title: widget.task == null ? "${AppLocalizations.of(context)!.newMessageAdded}" : "${AppLocalizations.of(context)!.updatedSuccessful}");
  }

  Future<void>SendTaskNotificationToEmployees(List<String> selectedEmployeeIds,bool update) async {
    final loginService = AdminLoginService();

    await loginService.notifyLateEmployees(
      employeeIds: selectedEmployeeIds,
      deviceMAC:
      FaceLocalData.adminMacId.toString(),
      title: "${AppLocalizations.of(context)!.taskUpdateAlert}!",
      messageBody:
      "${AppLocalizations.of(context)!.youHaveBeenAssignedANewTask}.",
    );



  }

  void _showFileSourceOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${AppLocalizations.of(context)!.chooseSource}',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.camera_alt, color: DColors.primary),
              ),
              title: Text('${AppLocalizations.of(context)!.camera}'),
              subtitle: Text('${AppLocalizations.of(context)!.takeAPhoto}'),
              onTap: () {
                Navigator.pop(context);
                _pickFromCamera();
              },
            ),
            SizedBox(height: 10.h),
            ListTile(
              leading: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.folder_open, color: DColors.primary),
              ),
              title: Text('${AppLocalizations.of(context)!.fileManager}'),
              subtitle: Text('${AppLocalizations.of(context)!.chooseFromFiles}'),
              onTap: () {
                Navigator.pop(context);
                _pickFromFiles();
              },
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  // Pick image from camera
  Future<void> _pickFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Pre-compress from camera
      );

      if (image != null) {
        // Create a PlatformFile-like object from camera image
        final file = File(image.path);
        final fileSize = await file.length();
        final fileName = image.name;

        setState(() {
          // Create a mock PlatformFile for camera image
          selectedFile = PlatformFile(
            name: fileName,
            size: fileSize,
            path: image.path,
          );
          isUploading = true;
        });

        await _processAndUploadFile(file, fileName, fileSize);
      }
    } catch (e) {
      print('Camera error: $e');
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)!.failedToAccessCamera}');
    }
  }

// Pick file from file manager
  Future<void> _pickFromFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          selectedFile = result.files.first;
          isUploading = true;
        });

        final file = result.files.first;

        if (file.path == null) {
          DSnackBar.informationSnackBar(
            title: AppLocalizations.of(context)!.unableToAccessFilePath,
          );
          setState(() {
            selectedFile = null;
            isUploading = false;
          });
          return;
        }

        await _processAndUploadFile(
          File(file.path!),
          file.name,
          file.size,
        );
      }
    } catch (e) {
      print('File picker error: $e');
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.failedToPickFile,
      );
      // Reset state on error
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
    }
  }

  Future<void> _processAndUploadFile(File file, String fileName, int fileSize) async {
    final provider = Provider.of<EmployeeSideLeaveProvider>(context, listen: false);
    final fileSizeInMB = fileSize / (1024 * 1024);

    print("Picked file: $fileName");
    print("Original size: ${fileSizeInMB.toStringAsFixed(2)} MB");

    if (fileSize > 10 * 1024 * 1024) {
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.fileTooLargeToProcess,
      );
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    print('Original path: ${file.path}');

    // Compress the file
    File? compressedFile;
    try {
      compressedFile = await FileCompressionHelper.compressFile(file);
    } catch (e) {
      print('Compression error: $e');
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.failedToCompressFile,
      );
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    if (compressedFile == null) {
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.failedToProcessFile,
      );
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    // Check compressed file size
    final compressedSize = await compressedFile.length();
    final compressedSizeInMB = compressedSize / (1024 * 1024);
    print("Compressed size: ${compressedSizeInMB.toStringAsFixed(2)} MB");

    // If compression made it bigger, use original file
    File fileToUpload;
    if (compressedSize > fileSize) {
      print("Compression increased size, using original file");
      fileToUpload = file;
    } else {
      fileToUpload = compressedFile;
    }

    final finalSize = await fileToUpload.length();
    if (finalSize > 1 * 1024 * 1024) {
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.fileSizeShouldBeLessThan1MB,
      );
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    // Upload file
    final String? uploadedUrl = await provider.uploadingfile(fileToUpload);

    setState(() {
      isUploading = false;
    });

    if (uploadedUrl != null) {
      print("File uploaded to: $uploadedUrl");

      // Download and prepare the newly uploaded file (not the old one!)
      try {
        final downloadedFile = await adminApiService.downloadAndPrepareFile(uploadedUrl);

        setState(() {
          uploadedFileUrl = uploadedUrl;
          if (downloadedFile != null) {
            selectedFile = downloadedFile;
          }
        });

        DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.fileUploaded,
        );
      } catch (e) {
        print("Error downloading uploaded file: $e");
        // Still set the URL even if download fails
        setState(() {
          uploadedFileUrl = uploadedUrl;
        });
        DSnackBar.informationSnackBar(
          title: AppLocalizations.of(context)!.failedToUploadFile,
        );
      }
    } else {
      print("Failed to upload file.");
      DSnackBar.informationSnackBar(
        title: AppLocalizations.of(context)!.failedToUploadFile,
      );
      setState(() {
        selectedFile = null;
      });
    }
  }
}
