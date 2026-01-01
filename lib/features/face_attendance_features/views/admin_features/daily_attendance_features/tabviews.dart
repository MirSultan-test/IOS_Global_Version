import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/daily_attendance_features/present_list_screen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/daily_attendance_features/shiftwiseScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../utility/constants/colors.dart';
import '../../../provider/admin_navigation_provider.dart';
import 'absent_list_screen.dart';
import 'overtime_list_screen.dart';

class TabViews extends StatefulWidget {
  final int initialIndex;
  final bool? fromHome;
  TabViews({super.key, this.initialIndex = 0,this.fromHome});
  @override
  _DailyAttendanceState createState() => _DailyAttendanceState();
}

class _DailyAttendanceState extends State<TabViews>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late AdminNavigationProvider _adminNavigationProvider;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this,initialIndex: widget.initialIndex);
    IfFromHomeOrNot();
  }
  Future<void> IfFromHomeOrNot() async
  {
    final adminNvProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
    if(widget.fromHome==null) {
      adminNvProvider.setFromHome(null);
        // print('comehereFromHome');
      }
    // print('comehereFromHomeelse');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _adminNavigationProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
  }

  @override
  void deactivate() {
    // deactivate() is called before dispose() and the widget tree isn't locked yet
    _adminNavigationProvider.setDailyAttendanceTabIndex(0);
    _adminNavigationProvider.setFromHome(null);
    super.deactivate();
  }

  @override
  void dispose() {
    _tabController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Container(),
        backgroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(10.h),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              Tab(text: AppLocalizations.of(context)!.present),
              Tab(text: AppLocalizations.of(context)!.absent),
              Tab(text: AppLocalizations.of(context)!.overtime),
              Tab(text: AppLocalizations.of(context)!.shiftWise),
            ],
            unselectedLabelColor: DColors.primary.withOpacity(0.6),
            labelStyle: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: DColors.primary),
            labelColor: DColors.primary,
            indicatorColor: DColors.primary, // Optional: indicator color
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          widget.fromHome==null?PresentListScreen():PresentListScreen(fromHome:widget.fromHome),
          AbsentListScreen(),
          OvertimeListScreen(),
          Shiftwisescreen(),

        ],
      ),
    );
  }
}