import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../utility/constants/colors.dart';

class EmployeeConfirmDialog extends StatefulWidget {
  final Uint8List imageData;
  final String name;
  final String empId;
  final String department;
  final String designation;
  final DateTime? time;

  /// Optional callbacks if you still want them
  final void Function(bool)? onResult; // receives true for OK, false for cancel

  const EmployeeConfirmDialog({
    Key? key,
    required this.imageData,
    required this.name,
    required this.empId,
    required this.department,
    required this.designation,
    this.time,
    this.onResult,
  }) : super(key: key);

  @override
  State<EmployeeConfirmDialog> createState() => _EmployeeConfirmDialogState();
}

class _EmployeeConfirmDialogState extends State<EmployeeConfirmDialog> {
  bool isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // image
            Container(
              width: 120.h,
              height: 120.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: DColors.primary.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.memory(
                  widget.imageData,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, st) => Container(
                    color: Colors.grey.shade200,
                    child: Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              widget.name,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.visible,
              softWrap: true,
            ),

            SizedBox(height: 16.h),
            _buildInfoRow('${AppLocalizations.of(context)?.employeeId}', widget.empId),
            SizedBox(height: 12.h),
            _buildInfoRow('${AppLocalizations.of(context)?.department}', widget.department),
            SizedBox(height: 12.h),
            _buildInfoRow('${AppLocalizations.of(context)?.designation}', widget.designation),

            if (widget.time != null) ...[
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Column(
                  children: [
                    Text(
                      _formatDigitalTime(widget.time!),
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.bold,
                        color: DColors.primary,
                        fontFamily: 'monospace',
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      '${AppLocalizations.of(context)?.time}',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: DColors.primary.withOpacity(0.8),
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // action buttons: Cancel and Okay
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isProcessing ? null : () => _closeDialog(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child:  Text('${AppLocalizations.of(context)?.cancel}', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isProcessing ? null : () => _onOkayPressed(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: isProcessing
                        ? SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        :  Text('${AppLocalizations.of(context)?.oK}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            '$label:',
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: Colors.grey),
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.visible,
            softWrap: true,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(fontSize: 14.sp, color: Colors.black87),
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.visible,
            softWrap: true,
          ),
        ),
      ],
    );
  }

  String _formatDigitalTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _closeDialog(bool result) {
    // optional callback
    if (widget.onResult != null) widget.onResult!(result);
    Navigator.of(context).pop(result);
  }

  Future<void> _onOkayPressed() async {
    setState(() => isProcessing = true);

    try {
      // If you need to perform async checks before returning true, do them here.
      // For now we just return true immediately:
      await Future.delayed(const Duration(milliseconds: 200)); // small UX delay
      _closeDialog(true);
    } catch (e) {
      // handle error, optionally show a snackbar
      _closeDialog(false);
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }
}