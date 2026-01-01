import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_navigation_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../utility/constants/colors.dart';
import '../../../utility/local_storage/local_data.dart';
import '../database/notification_db_helper.dart';
import '../models/notification_model.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
class NotificationPopup extends StatefulWidget {
  @override
  State<NotificationPopup> createState() => _NotificationPopupState();
}

class _NotificationPopupState extends State<NotificationPopup> {
  int nowCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    final count = await NotificationDbHelper().getUnreadCount();
    setState(() {
      nowCount = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '"${AppLocalizations.of(context)?.notifications}"',
            style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: DColors.primary),
            textAlign: TextAlign.center,
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Icon(
              Icons.close,
              color: DColors.primary,
              size: 20.sp,
            ),
          ),
        ],
      ),
      content: FutureBuilder<List<NotificationModel>>(
        future: NotificationDbHelper().getAllNotifications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            print('Error in NotificationPopup: ${snapshot.error}');
            return Text("${AppLocalizations.of(context)?.somethingWentWrong}");
          }

          final notifications = snapshot.data ?? [];
          if (notifications.isEmpty) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${AppLocalizations.of(context)?.empty}",
                  style: TextStyle(fontSize: 10.sp),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          }

          return SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (_, index) {
                // Reverse order: latest notification on top
                final n = notifications[notifications.length - index - 1];

                return InkWell(
                  onTap: () async {
                    if (!mounted) return;

                    Navigator.pop(context);
                    print("n.title : ${n.title}");

                    if(n.title.toString().toLowerCase().contains('notice'))
                    {
                      final employeeNavProvider = Provider.of<EmployeeNavigationProvider>(context,listen: false);
                      employeeNavProvider.setIndex(2);

                      return;
                    }


                    showSuccessPopup(
                      getLanguage(
                        context,
                        n.content ?? "${AppLocalizations.of(context)?.nA}",
                      ),
                      getLanguage(
                        context,
                        n.title ?? "${AppLocalizations.of(context)?.nA}",
                      ),
                    );

                    await NotificationDbHelper().markAsRead(n.id!);

                    final provider = Provider.of<EmployeeAttendanceProvider>(
                      context,
                      listen: false,
                    );
                    await provider.loadUnreadCount();
                    await _loadUnreadCount();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          (n.seen ?? false)
                              ? Icons.mark_email_read
                              : Icons.mark_email_unread,
                          color: (n.seen == 0) ? Colors.grey : DColors.primary,
                          size: 25.sp,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                getLanguage(context, n.title ?? "") ??
                                    '${AppLocalizations.of(context)?.nA}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                getLanguage(context, n.content ?? "") ??
                                    '${AppLocalizations.of(context)?.nA}',
                                style: TextStyle(fontSize: 11.sp),
                              ),
                              SizedBox(height: 4),
                              Text(
                                n.date != null
                                    ? DateFormat(
                                    'dd MMM, hh:mm a',
                                    LocalData.languageCode.split('-').first)
                                    .format(n.date!.subtract(Duration(hours: 2)))
                                    : '${AppLocalizations.of(context)?.noDate}',
                                style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );

        },
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton(
              onPressed: nowCount > 0
                  ? () async {
                await NotificationDbHelper().markAllAsRead();
                final provider = Provider.of<EmployeeAttendanceProvider>(
                    context,
                    listen: false);
                await provider.loadUnreadCount();
                await _loadUnreadCount();
                Navigator.pop(context);
              }
                  : null,
              style: TextButton.styleFrom(
                backgroundColor: nowCount > 0
                    ? DColors.primary.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                disabledBackgroundColor: Colors.grey.withOpacity(0.1),
              ),
              child: Text(
                '${AppLocalizations.of(context)?.markAllAsRead}',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: nowCount > 0 ? DColors.primary : Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: DColors.primary.withOpacity(0.1),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: Text(
                '${AppLocalizations.of(context)?.close}',
                style: TextStyle(fontSize: 10.sp, color: DColors.primary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void showSuccessPopup(String msg, String title) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 8,
        child: Container(
          constraints: BoxConstraints(maxWidth: 600),
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  color: DColors.primary,
                  size: 40,
                ),
              ),
              SizedBox(height: 20),

              // Title
              Text(
                getLanguage(context,title),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              SizedBox(height: 12),

              // Message
              Text(
                getLanguage(context, msg),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 24),

              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    '${AppLocalizations.of(context)?.oK}',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getLanguage(BuildContext context, String title) {
    final lowerTitle = title.trim().toLowerCase();

    switch (lowerTitle) {


      case "profile updated":
        return AppLocalizations.of(context)!.profileUpdated;

      case "your profile has been updated by admin.":
        return AppLocalizations.of(context)!.yourProfileHasBeenUpdatedByAdmin;

      default:
        return title;
    }
  }

}