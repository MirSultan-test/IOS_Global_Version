import 'dart:async';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/admin_navigation_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/daily_attendance_features/tabviews.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/daily_attendance_guide_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../utility/internet_manager/network_manager.dart';
import '../../../database/all_attendance_database.dart';
import '../../../models/attendance_model.dart';
import '../../../provider/daily_attendance_provider.dart';
import '../../../services/employee_api_service.dart';
import '../../../widgets/date_picker.dart';

class DailyAttendance extends StatefulWidget {

  const DailyAttendance({super.key});

  @override
  State<DailyAttendance> createState() => _DailyAttendanceState();
}

class _DailyAttendanceState extends State<DailyAttendance> {

  final allAttendanceLocalStorage = AllAttendanceDatabase();
  final employeApiService  = EmployeeApiService();
  Timer? _timer;
  //bool hasInternet = false;

  @override
  void initState() {
    // TODO: implement initState

    //startInternetListener();
    super.initState();
  }

  /*void startInternetListener() {
    // Initial check
    InternetManager.instance.isConnected().then((connected) {
      hasInternet = connected;
    });

    // Listen to connectivity changes
    InternetManager.instance.connectivityStream.listen((_) async {
      final connected = await InternetManager.instance.isConnected();
      if (connected != hasInternet) {
        hasInternet = connected;
        print('Internet status changedA: $hasInternet');
        if(!mounted) return;
        final dailyAttendanceProvider = Provider.of<DailyAttendanceProvider>(context,listen: false);
        await dailyAttendanceProvider.pushDoneAttendancesToApifromAdmin(context);
      }
    });
  }*/

  Future<bool> pushDoneAttendancesToApifromAdmin() async {

    List<AttendanceModel> allEmployeeAttendances = await allAttendanceLocalStorage.getAllAttendance(macId: FaceLocalData.adminMacId);
    final doneList = allEmployeeAttendances.where((a) => a.status == "sync_need").toList();

    if (doneList.isEmpty) {
      debugPrint('ClickFaceAdmin:No update punch');
      return false;
    }

    debugPrint('Total complete records to sync: ${doneList.length}');

    for (var attendance in doneList) {
      try {
        final empId = attendance.empId;
        final date = dateToString(attendance.date);
        final macId = attendance.macId!;

        int code =await employeApiService.punchAttendancetoAPI(
          empId: empId,
          date: date,
          macId: macId,
          checkIn: attendance.checkIn,
          lunchTimeCheckIn: null,
          lunchTimeCheckOut: null,
          status: "synced",
        );
        if(code!=200)
        {
          return false;
        }
        // await Future.delayed(Duration(milliseconds: 100));

        await allAttendanceLocalStorage.changethestatustoSynced(empId: empId, macId: macId,date:  date);


      } catch (e) {
        return false;
        print('ClickFaceAdmin:No update punch');
      }

    }



    debugPrint('ClickFaceAdmin:Pushed');
    return true;
  }

  String dateToString(DateTime date) {
    return date.toIso8601String().split('T').first; // Formats as YYYY-MM-DD
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.dailyAttendance,
          style:
              TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.help_outline,
              color: Colors.black,
              size: 20.h,
            ),
            onPressed: () async {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>DailyAttendanceGuidePage()));
            },
          ),
          SizedBox(width: 10,),
        ],
        centerTitle: true,
      ),
      body: Consumer2<DailyAttendanceProvider,AdminNavigationProvider>(
        builder: (context, attendanceProvider,adminNavigationProvider, child) {
          return Column(
            children: [
              DatePicker(),
              Expanded(child: TabViews(initialIndex: adminNavigationProvider.dailyAttendanceTabIndex,fromHome: adminNavigationProvider.fromHome,)),
            ],
          );
        },
      ),
    );
  }
}
