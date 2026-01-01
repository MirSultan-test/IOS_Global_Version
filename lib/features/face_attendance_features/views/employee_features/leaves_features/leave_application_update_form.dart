import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_side_leave_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/employee_api_service.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/constants/colors.dart';
import '../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../models/employee.dart';
import '../../../models/leave_application.dart';
import '../../../models/leave_status.dart';
import '../../../provider/leave_application_provider.dart';
import '../../../widgets/filecompression_helper.dart';

class LeaveApplicationUpdateForm extends StatefulWidget {
  final LeaveApplication leaveApplication;
  final Employee? employee;

  const LeaveApplicationUpdateForm({
    required this.leaveApplication,
    this.employee,
    Key? key,
  }) : super(key: key);

  @override
  _LeaveApplicationUpdateFormState createState() =>
      _LeaveApplicationUpdateFormState();
}

class _LeaveApplicationUpdateFormState
    extends State<LeaveApplicationUpdateForm> {
  final TextEditingController _descriptionController = TextEditingController();
  bool isUploading = false;

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(Duration(days: 1));
  DateTime _singleDate = DateTime.now();

  TimeOfDay? _fromTime;
  TimeOfDay? _toTime;
  TimeOfDay? _fStartHour;
  TimeOfDay? _fEndHour;
  TimeOfDay? _lStartHour;
  TimeOfDay? _lEndHour;

  List<DateTime> extendedLeaveDates = [];

  final List<String> leaveCategories = [
    'Maternity Leave',
    'Marriage Leave',
    'Paternity Leave',
    'Sick Leave',
    'Casual Leave',
    'Earned leave',
    'Without Pay Leave',
    'Rest Leave',
    'Others'
  ];
  String selectedLeaveCategory = 'Sick Leave';

  List<String> leaveTypes = [
    "Hourly Leave",
    "Full Day Leave",
    "Extended Leave",
  ];
  String selectedLeaveType = 'Hourly Leave';
  PlatformFile? selectedFile;
  String? uploadedFileUrl;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final app = widget.leaveApplication;

    // Parse description JSON
    try {
      final descMap = jsonDecode(app.description) as Map<String, dynamic>;
      _descriptionController.text = descMap['des'] ?? '';

      // Parse times if available
      if (descMap['fromTime'] != null && descMap['fromTime']
          .toString()
          .isNotEmpty) {
        final parts = descMap['fromTime'].toString().split(':');
        _fromTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      if (descMap['toTime'] != null && descMap['toTime']
          .toString()
          .isNotEmpty) {
        final parts = descMap['toTime'].toString().split(':');
        _toTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      if (descMap['fStartHour'] != null) {
        final parts = descMap['fStartHour'].toString().split(':');
        _fStartHour = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      if (descMap['fEndHour'] != null) {
        final parts = descMap['fEndHour'].toString().split(':');
        _fEndHour = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      if (descMap['lStartHour'] != null) {
        final parts = descMap['lStartHour'].toString().split(':');
        _lStartHour = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      if (descMap['lEndHour'] != null) {
        final parts = descMap['lEndHour'].toString().split(':');
        _lEndHour = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    } catch (e) {
      _descriptionController.text = app.description;
    }

    // Set leave category and type
    selectedLeaveCategory = app.leaveCategory;
    selectedLeaveType = app.leaveType;

    // Set dates
    if (app.startDate.isNotEmpty) {
      _startDate = DateTime.parse(app.startDate);
      _singleDate = DateTime.parse(app.startDate);
    }

    if (app.endDate.isNotEmpty) {
      _endDate = DateTime.parse(app.endDate);
    }

    // Set document URL
    uploadedFileUrl = app.documentUrl.isNotEmpty ? app.documentUrl : null;

    if (selectedLeaveType == 'Extended Leave') {
      _generateExtendedLeaveDates();
    }
  }

  void _generateExtendedLeaveDates() {
    extendedLeaveDates.clear();
    extendedLeaveDates.add(_startDate);
    extendedLeaveDates.add(_endDate);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EmployeeSideLeaveProvider>(
      builder: (BuildContext context, EmployeeSideLeaveProvider provider,
          Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppLocalizations.of(context)?.update} ${AppLocalizations.of(context)?.leaveApplication}',
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.employee != null && widget.employee!.imageFile != null) ...[
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: MemoryImage(widget.employee!.imageFile!),
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  Text(
                    '${AppLocalizations.of(context)?.employeeID}',
                    style: TextStyle(
                      color: DColors.primary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    enabled: false,
                    decoration: InputDecoration(
                      hintText: widget.employee!
                          .contactEmail
                          .split("|")
                          .length > 1
                          ? widget.employee?.contactEmail
                          .split("|")
                          .last
                          : widget.employee?.employeeId,
                      hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFD6E6F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: DColors.primary,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 8.sp),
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
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  controller: _descriptionController,
                  // enabled: false,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: '${AppLocalizations.of(context)?.describeYourProblems}',
                    hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFFD6E6F0)),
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
                _buildCustomDropdownField1(
                  items: leaveCategories,
                  selectedValue: selectedLeaveCategory,
                  label: "${AppLocalizations.of(context)?.leaveCategory}",
                  onChanged: (val) {
                    setState(() {
                      selectedLeaveCategory = val!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildCustomDropdownField2(
                  items: leaveTypes,
                  selectedValue: selectedLeaveType,
                  label: "${AppLocalizations.of(context)?.leaveType}",
                  onChanged: (val) {
                    setState(() {
                      selectedLeaveType = val!;
                      if (selectedLeaveType == 'Extended Leave') {
                        _generateExtendedLeaveDates();
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildDateTimeSection(),
                const SizedBox(height: 16),
                Text(
                  '${AppLocalizations.of(context)?.attachDocument}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: DColors.primary,
                    fontWeight: FontWeight.bold,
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
                      // Show bottom sheet with camera and file picker options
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
                            selectedFile?.name ?? "${AppLocalizations.of(context)?.chooseFile}",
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
                if (selectedFile != null || uploadedFileUrl != null)
                  ...[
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
                                  selectedFile?.name ?? '${AppLocalizations.of(context)?.nA}',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (selectedFile != null && selectedFile!.size > 0)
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
                                uploadedFileUrl = null;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    // Preview with zoom option
                    if (selectedFile != null &&
                        selectedFile!.path != null &&
                        _isImageFile(selectedFile!.name))
                      GestureDetector(
                        onTap: () {
                          _showImagePreview(context, selectedFile!.path!);
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 8),
                          height: 400.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              children: [
                                Center(
                                  child: Image.file(
                                    File(selectedFile!.path!),
                                    width: double.infinity,
                                    height: 400.h,
                                    fit: BoxFit.contain,
                                  ),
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
                                      size: 20.w,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    // Show uploaded file preview if available
                    if (uploadedFileUrl != null &&
                        selectedFile == null &&
                        _isImageFile(uploadedFileUrl!))
                      GestureDetector(
                        onTap: () {
                          _showImagePreview(context, uploadedFileUrl!, isUrl: true);
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: 8),
                          height: 400.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              children: [
                                Center(
                                  child: Image.network(
                                    uploadedFileUrl!,
                                    width: double.infinity,
                                    height: 400.h,
                                    fit: BoxFit.contain,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      );
                                    },
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.broken_image,
                                      size: 50.w,
                                      color: Colors.grey,
                                    ),
                                  ),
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
                                      size: 20.w,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: _updateApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.sp),
                      ),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)?.update}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
              '${AppLocalizations.of(context)?.chooseSource}',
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
              title: Text('${AppLocalizations.of(context)?.camera}'),
              subtitle: Text('${AppLocalizations.of(context)?.takeAPhoto}'),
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
              title: Text('${AppLocalizations.of(context)?.fileManager}'),
              subtitle: Text('${AppLocalizations.of(context)?.chooseFromFiles}'),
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
  // Add this method to check if file is an image
  bool _isImageFile(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic', 'heif'].contains(extension);
  }

  void _showImagePreview(BuildContext context, String imagePath, {bool isUrl = false}) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(20),
        child: Stack(
          children: [
            Center(
              child: Container(
                width: MediaQuery.of(context).size.width - 40,
                height: MediaQuery.of(context).size.width - 40,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 5.0,
                    boundaryMargin: EdgeInsets.all(double.infinity),
                    child: isUrl
                        ? Image.network(
                      imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.broken_image, size: 100.w),
                    )
                        : Image.file(
                      File(imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.broken_image, size: 100.w),
                    ),
                  ),
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 20,
              right: 20,
              child: Material(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String getFileNameWithExtension(String url) {
    final uri = Uri.parse(url);
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
  }

  Widget _buildDateTimeSection() {
    switch (selectedLeaveType) {
      case 'Hourly Leave':
        return _buildHourlyLeaveSection();
      case 'Full Day Leave':
        return _buildFullDayLeaveSection();
      case 'Extended Leave':
        return _buildExtendedLeaveSection();
      default:
        return Container();
    }
  }

  Widget _buildHourlyLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppLocalizations.of(context)?.selectDate}',
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        _buildDateField(_singleDate, (picked) {
          setState(() {
            _singleDate = picked;
          });
        }),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.of(context)?.fromTime}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: DColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTimeField(
                    context,
                    _fromTime,
                        (picked) {
                      setState(() {
                        _fromTime = picked;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.of(context)?.toTime}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: DColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTimeField(
                    context,
                    _toTime,
                        (picked) {
                      setState(() {
                        _toTime = picked;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFullDayLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppLocalizations.of(context)?.selectDate}',
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        _buildDateField(_singleDate, (picked) {
          setState(() {
            _singleDate = picked;
          });
        }),
      ],
    );
  }

  Widget _buildExtendedLeaveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.of(context)?.startDate}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: DColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDateField(_startDate, (picked) {
                    setState(() {
                      _startDate = picked;
                      _endDate = _startDate.add(Duration(days: 1));
                      _generateExtendedLeaveDates();
                    });
                  }),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.of(context)?.endDate}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: DColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDateField(_endDate, (picked) {
                    setState(() {
                      _endDate = picked;
                      if (_endDate.isBefore(_startDate) ||
                          _endDate.isAtSameMomentAs(_startDate)) {
                        _startDate = _endDate.subtract(Duration(days: 1));
                      }
                      _generateExtendedLeaveDates();
                    });
                  }),
                ],
              ),
            ),
          ],
        ),
        if (extendedLeaveDates.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${AppLocalizations.of(context)?.leaveSchedule}',
            style: TextStyle(
              fontSize: 14.sp,
              color: DColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD6E6F0)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              children: extendedLeaveDates
                  .asMap()
                  .entries
                  .map((entry) {
                int index = entry.key;
                DateTime date = entry.value;
                bool isFirst = index == 0;
                bool isLast = index == extendedLeaveDates.length - 1;

                return Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: index > 0
                        ? Border(top: BorderSide(color: Color(0xFFD6E6F0)))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          DateFormat('dd MMM yyyy').format(date),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isFirst) ...[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppLocalizations.of(context)?.startDay}',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: DColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              _buildTimeField(
                                context,
                                _fStartHour,
                                    (picked) {
                                  setState(() {
                                    _fStartHour = picked;
                                  });
                                },
                                isSmall: true,
                              ),
                              const SizedBox(height: 4),
                              _buildTimeField(
                                context,
                                _fEndHour,
                                    (picked) {
                                  setState(() {
                                    _fEndHour = picked;
                                  });
                                },
                                isSmall: true,
                              ),
                            ],
                          ),
                        ),
                      ] else
                        if (isLast) ...[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppLocalizations.of(context)?.endDay}',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: DColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _buildTimeField(
                                  context,
                                  _lStartHour,
                                      (picked) {
                                    setState(() {
                                      _lStartHour = picked;
                                    });
                                  },
                                  isSmall: true,
                                ),
                                const SizedBox(height: 4),
                                _buildTimeField(
                                  context,
                                  _lEndHour,
                                      (picked) {
                                    setState(() {
                                      _lEndHour = picked;
                                    });
                                  },
                                  isSmall: true,
                                ),
                              ],
                            ),
                          ),
                        ] else
                          ...[
                            Expanded(
                              flex: 2,
                              child: Center(
                                child: Text(
                                  '${AppLocalizations.of(context)?.fullDay}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                          ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimeField(BuildContext context,
      TimeOfDay? time,
      void Function(TimeOfDay) onTimePicked, {
        bool isSmall = false,
      }) {
    return GestureDetector(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: time ?? TimeOfDay(hour: 6, minute: 0),
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onTimePicked(picked);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFD6E6F0)),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 8 : 16,
          vertical: isSmall ? 8 : 12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              time != null
                  ? "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}"
                  : (isSmall ? 'HH:MM' : 'Select Time'),
              style: TextStyle(
                fontSize: isSmall ? 10.sp : 12.sp,
                color: Colors.grey,
              ),
            ),
            Icon(
              Icons.access_time,
              color: DColors.primary,
              size: isSmall ? 16 : 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateApplication() async {
    CustomAlertDialog()
        .showAlertCircular('${AppLocalizations.of(context)?.updating}');
    print('click:updateApplication');
    String startDateStr;
    String endDateStr;

    switch (selectedLeaveType) {
      case 'Hourly Leave':
        startDateStr = _singleDate
            .toIso8601String()
            .split('T')
            .first;
        endDateStr = "";
        break;
      case 'Full Day Leave':
        startDateStr = _singleDate
            .toIso8601String()
            .split('T')
            .first;
        endDateStr = "";
        _fromTime = null;
        _toTime = null;
        break;
      case 'Extended Leave':
        startDateStr = _startDate
            .toIso8601String()
            .split('T')
            .first;
        endDateStr = _endDate
            .toIso8601String()
            .split('T')
            .first;
        _fromTime = null;
        _toTime = null;
        break;
      default:
        startDateStr = DateTime
            .now()
            .toIso8601String()
            .split('T')
            .first;
        endDateStr = DateTime
            .now()
            .toIso8601String()
            .split('T')
            .first;
    }

    Map<String, dynamic> descriptionMap = {
      "des": _descriptionController.text,
      "fStartHour": _fStartHour?.hour != null
          ? "${_fStartHour!.hour}:${_fStartHour!.minute.toString().padLeft(2, '0')}"
          : null,
      "fEndHour": _fEndHour?.hour != null
          ? "${_fEndHour!.hour}:${_fEndHour!.minute.toString().padLeft(2, '0')}"
          : null,
      "lStartHour": _lStartHour?.hour != null
          ? "${_lStartHour!.hour}:${_lStartHour!.minute.toString().padLeft(2, '0')}"
          : null,
      "lEndHour": _lEndHour?.hour != null
          ? "${_lEndHour!.hour}:${_lEndHour!.minute.toString().padLeft(2, '0')}"
          : null,
      "fromTime": (_fromTime != null && _toTime != null)
          ? "${_fromTime?.hour}:${_fromTime?.minute.toString().padLeft(2, '0')}"
          : "",
      "toTime": (_fromTime != null && _toTime != null)
          ? "${_toTime?.hour}:${_toTime?.minute.toString().padLeft(2, '0')}"
          : "",
    };

    String encodedDescription = jsonEncode(descriptionMap);

    final updatedApplication = LeaveApplication(
      id: widget.leaveApplication.id,
      approverName: widget.leaveApplication.approverName,
      employeeId: widget.leaveApplication.employeeId,
      deviceMAC: widget.leaveApplication.deviceMAC,
      description: encodedDescription,
      status: widget.leaveApplication.status,
      employeeName: widget.leaveApplication.employeeName,
      startDate: startDateStr,
      endDate: endDateStr,
      leaveType: selectedLeaveType,
      leaveCategory: selectedLeaveCategory,
      documentUrl: uploadedFileUrl ?? "",
    );
    print('click:updateApplication2');

    try {
      bool isUpdated = await EmployeeApiService().updateLeaveApplication(updatedApplication);
      if(!isUpdated)
      {
        throw Exception("update not working ");

      }
      else
      {
        final leaveProvider  = Provider.of<LeaveApplicationProvider>(context,listen: false);
        await leaveProvider.getAllApplication(
            updatedApplication.deviceMAC);
        DSnackBar.successSnackBar(
            title: "${AppLocalizations.of(context)?.applicationSubmittedSuccessfully}!");

        Navigator.pop(context);
        Navigator.pop(context,updatedApplication);

      }
    } catch (e) {
      print("Error updating application: $e");
      DSnackBar.errorSnackBar(
          title: "${AppLocalizations.of(context)?.somethingWentWrong}.");
      Navigator.pop(context);
      Navigator.pop(context);
    }
    print('click:updateApplication3');


  }

  Widget _buildCustomDropdownField1({
    required List<String> items,
    required String? selectedValue,
    required String label,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getLeaveTypeLanguage(context, label),
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          isDense: false,
          value: selectedValue,
          onChanged: onChanged,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 8.sp,
              vertical: 4.5.sp,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: const Color(0xFFD6E6F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Color(0xFFD6E6F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: DColors.primary),
            ),
          ),
          icon: Icon(Icons.expand_more, color: Colors.grey),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                getLeaveTypeLanguage(context, item),
                style: TextStyle(
                    fontSize: 12.sp,
                    color: DColors.fBlack,
                    fontWeight: FontWeight.normal),
              ),
            );
          }).toList(),
          validator: (value) =>
          value == null ? '${AppLocalizations.of(context)?.pleaseSelectAnOption}' : null,
        ),
      ],
    );
  }

  Widget _buildCustomDropdownField2({
    required List<String> items,
    required String? selectedValue,
    required String label,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getLeaveCategoryLanguage(context, label),
          style: TextStyle(
            fontSize: 12.sp,
            color: DColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          isDense: false,
          value: selectedValue,
          onChanged: onChanged,
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.never,
            labelStyle: TextStyle(
              fontSize: 12.sp,
              color: Colors.black.withOpacity(0.6),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 8.sp,
              vertical: 4.5.sp,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: const Color(0xFFD6E6F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: Color(0xFFD6E6F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: BorderSide(color: DColors.primary),
            ),
          ),
          icon: Icon(Icons.expand_more, color: Colors.grey),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: TextStyle(
                    fontSize: 12.sp,
                    color: DColors.fBlack,
                    fontWeight: FontWeight.normal),
              ),
            );
          }).toList(),
          validator: (value) =>
          value == null ? '${AppLocalizations.of(context)?.pleaseSelectAnOption}' : null,
        ),
      ],
    );
  }

  Future<void> downloadAndOpenFile(String url) async {
    try {
      bool granted = await requestNecessaryPermissions();
      if (!granted) {
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)?.pleaseGiveNecessaryPermission}!");
        return;
      }

      // Get appropriate directory
      Directory dir;
      if (Platform.isAndroid) {
        dir = Directory(
            '/storage/emulated/0/Download'); // Android downloads folder
        if (!await dir.exists()) {
          dir = await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory(); // iOS
      }

      String fileName = p.basename(url);
      String filePath = '${dir.path}/$fileName';

      await downloadFileWithDialog(
        context: context,
        url: url,
        filePath: filePath,
      );

      print("Downloaded to: $filePath");

      // Verify file exists before opening
      if (await File(filePath).exists()) {
        await OpenFile.open(filePath);
      } else {
        print("Downloaded file not found");
      }
    } catch (e) {
      print("Error downloading: $e");
    }
  }

  Future<void> downloadFileWithDialog({
    required BuildContext context,
    required String url,
    required String filePath,
  }) async {
    final ValueNotifier<double> progress = ValueNotifier<double>(0.0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            "${AppLocalizations.of(context)?.downloadingFile}",
            style: TextStyle(
                color: Colors.black.withOpacity(0.6),
                fontSize: 20.sp,
                fontWeight: FontWeight.w600),
          ),
          content: ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LinearProgressIndicator(value: value),
                  const SizedBox(height: 16),
                  Text("${(value * 100).toStringAsFixed(0)}%",
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: DColors.popUpBody)),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Allow canceling the dialog
              },
              child:  Text("${AppLocalizations.of(context)?.close}"),
            ),
          ],
        );
      },
    );

    try {
      Dio dio = Dio();
      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            progress.value = received / total;
          }
        },
      );

      Navigator.of(context).pop(); // Close dialog on success

      DSnackBar.successSnackBar(title: "${AppLocalizations.of(context)?.downloadCompletedSuccessfully}!");
    } catch (e) {
      Navigator.of(context).pop(); // Close dialog on failure

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            "${AppLocalizations.of(context)?.downloadFailed}",
            style: TextStyle(
                color: Colors.black.withOpacity(0.6),
                fontSize: 20.sp,
                fontWeight: FontWeight.w600),
          ),
          content: Text("${AppLocalizations.of(context)?.anErrorOccurred}:\n$e",
              style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: DColors.popUpBody)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child:  Text("${AppLocalizations.of(context)?.oK}"),
            ),
          ],
        ),
      );
    }
  }

  Future<bool> requestNecessaryPermissions() async {
    if (Platform.isAndroid) {
      final permissions = [
        Permission.storage,
        // Permission.manageExternalStorage,
      ];

      for (final permission in permissions) {
        if (await permission.isDenied || await permission.isPermanentlyDenied) {
          final result = await permission.request();
        }
      }
      return true;
    } else if (Platform.isIOS) {
      final photosPermission = Permission.photos;
      if (await photosPermission.isDenied ||
          await photosPermission.isPermanentlyDenied) {
        final result = await photosPermission.request();
        if (!result.isGranted) {
          print("Photos permission denied on iOS.");
          return false;
        }
      }
      return true;
    }

    print("Unsupported platform.");
    return false;
  }

  Widget _buildDateField(DateTime date, void Function(DateTime) onDatePicked) {
    final formattedDate = DateFormat('dd MMMM yyyy').format(date);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFD6E6F0)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ListTile(
        title: Text(
          formattedDate,
          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        trailing: Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2025),
            lastDate: DateTime(2026),
          );
          if (picked != null) {
            onDatePicked(picked);
          }
        },
        dense: true,
      ),
    );
  }
  // Common method to process and upload file
  Future<void> _processAndUploadFile(File file, String fileName, int fileSize) async {
    final provider = Provider.of<EmployeeSideLeaveProvider>(context,listen: false);
    final fileSizeInMB = fileSize / (1024 * 1024);

    print("Picked file: $fileName");
    print("Original size: ${fileSizeInMB.toStringAsFixed(2)} MB");

    if (fileSize > 10 * 1024 * 1024) {
      DSnackBar.informationSnackBar(
        title: '${AppLocalizations.of(context)?.fileTooLargeToProcess}',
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
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.failedToCompressFile}');
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    if (compressedFile == null) {
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.failedToProcessFile}');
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

    if (compressedSize > 1 * 1024 * 1024) {
      DSnackBar.informationSnackBar(
        title: '${AppLocalizations.of(context)?.fileSizeShouldBeLessThan1MB}',
      );
      setState(() {
        selectedFile = null;
        isUploading = false;
      });
      return;
    }

    // Upload compressed file
    final String? uploadedUrl = await provider.uploadingfile(compressedFile);

    setState(() {
      isUploading = false;
    });

    if (uploadedUrl != null) {
      print("File uploaded to: $uploadedUrl");
      setState(() {
        uploadedFileUrl = uploadedUrl;
      });
      DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)?.fileUploaded}');
    } else {
      print("Failed to upload file.");
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.failedToUploadFile}');
      setState(() {
        selectedFile = null;
      });
    }
  }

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
          DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.unableToAccessFilePath}');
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
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.failedToPickFile}');
    }
  }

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
      DSnackBar.informationSnackBar(title: '${AppLocalizations.of(context)?.failedToAccessCamera}');
    }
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

}