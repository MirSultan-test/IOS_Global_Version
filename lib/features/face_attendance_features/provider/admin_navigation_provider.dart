import 'dart:convert';

import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/models/device_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utility/snackbar_toast/snack_bar.dart';
import '../../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../database/admin_notification_db_helper.dart';
import '../database/device_database.dart';
import '../database/employeeSyncDbHelper.dart';
import '../database/notification_db_helper.dart';
import '../localData/face_localdata.dart';
import '../models/employee.dart';
import '../models/notification_model.dart';
import '../services/admin_notification_service.dart';
import '../services/employee_list_sync_service.dart';

class AdminNavigationProvider with ChangeNotifier {
  int _currentIndex = 0;
  int _unreadCount = 0;
  int _dailyAttendanceTabIndex = 0;
  bool? _fromHome;
  final deviceService = DeviceDatabase();
  final AdminNotificationService _notificationService =
      AdminNotificationService();
  final EmployeeListSyncService _employeeListSyncService =
      EmployeeListSyncService();
  final _userDatabase = UserDatabase();

  bool get isConnected => _notificationService.isConnected;
  bool get isConnectedListSyncService => _employeeListSyncService.isConnected;

  bool get isConnecting => _notificationService.isConnecting;
  bool get isConnectingListSyncService => _employeeListSyncService.isConnecting;

  int get dailyAttendanceTabIndex => _dailyAttendanceTabIndex;

  int get unreadCount => _unreadCount;
  bool? get fromHome=> _fromHome;

  AdminNavigationProvider() {
    _currentIndex = 0;
  }

  int get currentIndex => _currentIndex;

  void setIndex(int index,{bool? fromHome}) {
    _currentIndex = index;
    if(fromHome!=null)
      {
        _fromHome = fromHome;
      }
    notifyListeners();
  }

  void setDailyAttendanceTabIndex(int index) {
    _dailyAttendanceTabIndex = index;
    // notifyListeners();
  }

  void setFromHome(bool? value)
  {
    _fromHome = value;
  }
  void clearData() {
    _unreadCount = 0;
    notifyListeners();
  }

  Future<void> connectNotificationSocket({required String email}) async {
    await _notificationService.connect(email);
  }
  Future<void> connectEmployeeListSyncSocket({required String macId}) async {
    await _employeeListSyncService.connect(macId: macId);
  }

  void disconnectNotificationSocket() {
    _notificationService.disconnect();
  }
  void disconnectEmployeeListSyncSocket() {
    _employeeListSyncService.disconnect();
  }

  Future<void> loadUnreadCount() async {
    _unreadCount = await AdminNotificationDbHelper().getUnreadCount();
    notifyListeners();
  }

  void setNotificationHandler(Function(String) handler) {
    _notificationService.onNotificationReceived = (message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);

      await AdminNotificationDbHelper().insertNotification(model);

      List<DeviceModel> allDevices  = await deviceService.getDevices();
      // Check if content contains "deleted"
      if ((model.title ?? '').toLowerCase().contains('unassigned')) {

        int numberOfDevices = allDevices.length;
        if(numberOfDevices==0)
          {
            FaceLocalData.logOut = true;
          }
        else
          {
            for(var device in allDevices)
              {
                if(device.macAddress == model.content)
                  {
                    deviceService.deleteDevice(device.macAddress!);

                  }
              }
            allDevices = await deviceService.getDevices();
            if (allDevices.isEmpty) {
            FaceLocalData.logOut = true;
          } else {
            FaceLocalData.logOut = false;
          }
        }

        print('found Unassigned ');


        FaceLocalData.saveApiData();
        return;
      }

      _unreadCount = await AdminNotificationDbHelper().getUnreadCount();
      notifyListeners();

      handler(message); // if needed externally
    };
  }


  void setEmployeeListSyncHandler(Function(String) handler) {
    _employeeListSyncService.onNotificationReceived = (message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);
      debugPrint(
          'NotificationModel => '
              'id: ${model.id}, '
              'title: ${model.title}, '
              'content: ${model.content}, '
              'seen: ${model.seen}, '
              'receiver: ${model.receiver}, '
              'type: ${model.type}, '
              'date: ${model.date}'
      );

      await EmployeeSyncDbHelper().insertNotification(model);

      handler(message);
    };
  }

  Future<void> showLoadingAndLogout(BuildContext context) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Logging out...',
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
              ],
            ),
          ),
        ),
      );

      // Optional API logic — uncomment if needed
      // try {
      //   final AdminLoginService adminApiService = AdminLoginService();
      //   await adminApiService.checkForDeviceIfNotThenSetFalse(
      //     LocalData.userEmail,
      //     FaceLocalData.adminMacId,
      //   );
      // } catch (e, stack) {
      //   debugPrint('API error during logout: $e\n$stack');
      // }

      // Reset app state or shared preferences
      try {
        await resetSimpleData(); // assuming this is async
      } catch (e, stack) {
        debugPrint('Error while resetting data: $e\n$stack');
      }

      FaceLocalData.logOut = false;

      // Navigate to the main screen
      try {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
          (Route<dynamic> route) => false,
        );
      } catch (e, stack) {
        debugPrint('Navigation error: $e\n$stack');
      }
    } catch (e, stack) {
      debugPrint('Unexpected error in logout flow: $e\n$stack');
      Navigator.pop(context); // Close loading dialog if something goes wrong
      DSnackBar.errorSnackBar(title: "Logout failed: $e");
    }
  }

  Future<void> resetSimpleData() async {
    final notiDbHelper = AdminNotificationDbHelper();
    await notiDbHelper.clearAllNotifications();

    await FaceLocalData.resetAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
  }
}
