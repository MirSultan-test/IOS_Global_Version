import 'dart:convert';
import 'dart:io';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/facedatabasehelper.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/userdatabase.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/deptDesigProvider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/qr_scanner_features/connect_device_manual_face_attendance.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../database/all_attendance_database.dart';
import '../../../../localData/face_localdata.dart';
import '../../../../models/device_model.dart';
import '../../../../models/employee.dart';
import '../../../../models/leave_application.dart';
import '../../../../models/notification_model.dart';
import '../../../../models/rules.dart';
import '../../../../provider/admin_management_provider.dart';
import '../../../../provider/admin_navigation_provider.dart';
import '../../../../provider/daily_attendance_provider.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../provider/home_page_provider.dart';
import '../../../../provider/leave_application_provider.dart';
import '../../../../provider/task_provider.dart';
import '../../../../provider/time_provider.dart';
import '../../../../services/isolate_service.dart';
import 'device_settings_page.dart';

class DeviceManagement extends StatefulWidget {
  const DeviceManagement({super.key});

  @override
  State<DeviceManagement> createState() => _DeviceManagementState();
}

class _DeviceManagementState extends State<DeviceManagement> {


  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<DeviceManagementProvider>(
      builder: (BuildContext context, DeviceManagementProvider provider,
          Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.deviceManagement,
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
            actions: [
              if (provider.deviceList.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.info_outline, color: Colors.grey.shade600),
                  onPressed: () {
                    _showInfoDialog(context);
                  },
                ),
            ],
          ),
          body: RefreshIndicator(
              onRefresh: () async {
                if(FaceLocalData.employeeAdminEmail.isNotEmpty)
                {
                  await provider.getAllDevicesFromApi(FaceLocalData.adminMacId,adminEmail: FaceLocalData.employeeAdminEmail);
                }
                else
                {
                  await provider.getAllDevicesFromApi(FaceLocalData.adminMacId,adminEmail: LocalData.userEmail);
                }
              },
              child:provider.deviceList.isEmpty
                  ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  _buildEmptyState(),
                ],
              )
                  : Column(
                children: [
                  // Device list
                  Expanded(
                    child: ListView.separated(
                      physics: AlwaysScrollableScrollPhysics(),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      itemCount: provider.deviceList.length,
                      itemBuilder: (context, index) {
                        final device = provider.deviceList[index];
                        final isActive = provider.isDeviceActive(
                            provider.deviceList[index].macAddress!);

                        return AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          child: InkWell(
                            onTap: () {
                              _showDeviceOptionsDialog(
                                  context, provider, index);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? DColors.primary.withOpacity(0.02)
                                    : Colors.white,
                                border: Border.all(
                                  color: isActive
                                      ? DColors.primary.withOpacity(0.3)
                                      : Colors.grey.shade400,
                                  width: isActive ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: isActive
                                    ? [
                                  BoxShadow(
                                    color: DColors.primary
                                        .withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  // Device icon with status indicator
                                  Stack(
                                    children: [
                                      SvgPicture.asset(
                                        DIcons.face_at_machine,
                                        height: 50.h,
                                        color:
                                        isActive ? DColors.primary : null,
                                      ),
                                      if (isActive)
                                        Positioned(
                                          right: 0,
                                          top: 0,
                                          child: Container(
                                            width: 12.w,
                                            height: 12.w,
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 2),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),

                                  SizedBox(width: 16.w),

                                  // Device info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                device.firmwareVersion!=null&&device.firmwareVersion!.isNotEmpty?device.firmwareVersion!:device.deviceName!,
                                                style: TextStyle(
                                                  fontWeight: isActive
                                                      ? FontWeight.w700
                                                      : FontWeight.w600,
                                                  fontSize: 16.sp,
                                                  color: isActive
                                                      ? DColors.primary
                                                      : DColors.fBlack,
                                                ),
                                              ),
                                            ),
                                            if (isActive) ...[
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 8.w,
                                                    vertical: 2.h),
                                                decoration: BoxDecoration(
                                                  color: DColors.success,
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      12),
                                                ),
                                                child: Text(
                                                  AppLocalizations.of(context)!.active,
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10.w,
                                              ),
                                            ]
                                          ],
                                        ),
                                        SizedBox(height: 4.h),
                                        // Text(
                                        //   device.macAddress!,
                                        //   style: TextStyle(
                                        //     fontSize: 12.sp,
                                        //     color: Colors.grey.shade600,
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                  ),

                                  // Action buttons
                                  Column(
                                    children: [
                                      // Settings button
                                      // IconButton(
                                      //   onPressed: () {
                                      //     Navigator.push(
                                      //         context,
                                      //         MaterialPageRoute(
                                      //             builder: (context) =>
                                      //                 DeviceSettingsPage(
                                      //                     index: index)));
                                      //   },
                                      //   icon: SvgPicture.asset(
                                      //     DIcons.management_settings,
                                      //     height: 20.sp,
                                      //     color: isActive
                                      //         ? DColors.primary
                                      //         : Colors.grey.shade600,
                                      //   ),
                                      // ),

                                      // Active/Inactive toggle
                                      GestureDetector(
                                        onTap: () async {
                                          if (!isActive) {
                                            await _confirmActivateDevice(
                                                context, provider, index);
                                          }
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(1),
                                          decoration: BoxDecoration(
                                            color: isActive
                                                ? DColors.primary
                                                : Colors.grey.shade100,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            isActive
                                                ? Icons.radio_button_checked
                                                : Icons
                                                .radio_button_unchecked,
                                            size: 30.sp,
                                            color: isActive
                                                ? Colors.white
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),

                                    ],
                                  ),
                                  SizedBox(width: 5.w,),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )),
          bottomNavigationBar: !FaceLocalData.employeeRemember?Padding(
            padding: EdgeInsets.all(20.h),
            child: SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              ConnectDeviceManualFaceAttendance(
                                  fromAddAnotherDevice: true)));
                },
                icon: Icon(Icons.add, color: Colors.white),
                label: Text(
                  AppLocalizations.of(context)!.addNewDevice,
                  style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.w),
                  ),
                ),
              ),
            ),
          ):null,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            DIcons.no_device,
            height: 200.h,
          ),
          SizedBox(height: 20.h),
          Text(
            AppLocalizations.of(context)!.noDevicesFound,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 8.h),

        ],
      ),
    );
  }

  Future<void> _showDeviceOptionsDialog(
      BuildContext context, DeviceManagementProvider provider, int index) async {
    final isActive =
    provider.isDeviceActive(provider.deviceList[index].macAddress!);

    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                DeviceSettingsPage(index: index, isActive: isActive,macId:provider.deviceList[index].macAddress??"" )));
    disconnectAllBluetoothDevices();
  }

  Future<void> _confirmActivateDevice(BuildContext context,
      DeviceManagementProvider provider, int index) async {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return WillPopScope(
              onWillPop: () async => !isLoading,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                contentPadding: EdgeInsets.zero,
                content: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Header with icon
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: DColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.devices,
                                color: DColors.primary,
                                size: 24.h,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              AppLocalizations.of(context)!.active,
                              style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 20.sp,fontWeight: FontWeight.w600),textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Content
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[700],
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(text: '${AppLocalizations.of(context)!.areYouSureYouWantToActivate} ',style:TextStyle(color: DColors.popUpBody)),
                            TextSpan(
                              text: '"${provider.deviceList[index].deviceName}"',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600
                                  ,color: DColors.popUpBody
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Cancel Button
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.pop(dialogContext),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.cancel,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Activate Button
                          ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                              setState(() => isLoading = true);
                              try {
                                bool hasInternet = await checkInternet();
                                if(!hasInternet)
                                {
                                  DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.pleaseCheckYourNetworkConnection);
                                  setState(() => isLoading = false);
                                  return ;
                                }


                                await localSaving(
                                    provider.deviceList[index]);
                                print('new Mac ID : ${FaceLocalData.adminMacId}');

                                await faceDatabaseHelper().ensureMacIdInitialized(FaceLocalData.adminMacId);
                                await AllAttendanceDatabase().ensureMacIdInitialized(FaceLocalData.adminMacId);
                                await provider.setActiveDeviceByMac(provider.deviceList[index].macAddress!);

                                bool tableEmpty = await faceDatabaseHelper().isPayPeriodisEmpty(macId:provider.deviceList[index].macAddress!);
                                if(!tableEmpty)
                                {
                                  await LocalPushToAdminNavigationPage(context);
                                  await DissconnectEmployeeSyncWebsocketAndConnectNewOne();
                                  // callIsolateForEmployeeList(macId : provider.deviceList[index].macAddress!);
                                }
                                else
                                {
                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.setBool('firstTime', false);

                                  await pushToAdminNavigationPage(context);
                                  await DissconnectEmployeeSyncWebsocketAndConnectNewOne();

                                }



                                await provider.setActiveDeviceByMac(
                                    provider.deviceList[index].macAddress!);
                                Navigator.pop(dialogContext);
                                DSnackBar.successSnackBar(
                                    title: AppLocalizations.of(context)!.deviceActivatedSuccessfully,
                                    icon: 0);
                              } catch (e) {
                                Navigator.pop(dialogContext);
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.failedToActivateDevice,);
                              } finally {
                                setState(() => isLoading = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              disabledBackgroundColor:
                              DColors.primary.withOpacity(0.6),
                            ),
                            child: isLoading
                                ? CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            )
                                : Text(
                              AppLocalizations.of(context)!.activate,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> localSaving(DeviceModel deviceModel) async {
    print('new MacID : ${deviceModel.macAddress}');
    FaceLocalData.adminMacId = deviceModel.macAddress!;
    // print('FaceLocalData : ${FaceLocalData.adminMacId}');
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setBool('firstTime', false);

    await FaceLocalData.saveAdminData();
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context)!.deviceManagement,
              style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 20.sp,fontWeight: FontWeight.w600),textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Text(AppLocalizations.of(context)!.multipleDevicesNote,
          style: TextStyle(fontSize: 14.sp,color: DColors.popUpBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.gotIt),
          ),
        ],
      ),
    );
  }

  Future<void> pushToAdminNavigationPage(BuildContext context) async {
    print('sony:pushToNavigation');

    int sickLeave = 0, casualLeave = 0, annualLeave = 0,
        maternityLeave = 0, paternityLeave = 0, bereavementLeave = 0,
        marriageLeave = 0, compensatoryLeave = 0, unpaidLeave = 0,
        studyLeave = 0, emergencyLeave = 0, publicHoliday = 0,
        adoptionLeave = 0, parentalLeave = 0, religiousLeave = 0,
        otherLeave = 0;

    final sickKeywords = ['sick', 'sick leave'];
    final casualKeywords = ['casual', 'casual leave'];
    final annualKeywords = ['annual', 'annual leave'];
    final maternityKeywords = ['maternity', 'maternity leave'];
    final paternityKeywords = ['paternity', 'paternity leave'];
    final bereavementKeywords = ['bereavement', 'bereavement leave'];
    final marriageKeywords = ['marriage', 'marriage leave'];
    final compensatoryKeywords = ['compensatory', 'compensatory leave'];
    final unpaidKeywords = ['unpaid', 'unpaid leave'];
    final studyKeywords = ['study', 'study leave'];
    final emergencyKeywords = ['emergency', 'emergency leave'];
    final publicHolidayKeywords = ['public holiday'];
    final adoptionKeywords = ['adoption', 'adoption leave'];
    final parentalKeywords = ['parental', 'parental leave'];
    final religiousKeywords = ['religious', 'religious leave'];

    try {
      final timeProvider = Provider.of<TimeProvider>(context, listen: false);
      await timeProvider.initialize();

      final adminManagementProvider =
      Provider.of<AdminManagementProvider>(context, listen: false);
      final dAProvider =
      Provider.of<DailyAttendanceProvider>(context, listen: false);
      final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
      final deviceProvider =
      Provider.of<DeviceManagementProvider>(context, listen: false);
      final leaveProvider =
      Provider.of<LeaveApplicationProvider>(context, listen: false);
      final homeProvider = Provider.of<HomePageProvider>(context, listen: false);
      final navProvider =
      Provider.of<AdminNavigationProvider>(context, listen: false);
      print('sony:pushToNavigation1');
      final taskProvider =
      Provider.of<TaskProvider>(context, listen: false);
      final deptProvider = Provider.of<DeptDesigProvider>(context, listen: false);

      deptProvider.loadDepartmentFromApi(macId: FaceLocalData.adminMacId);
      try {
        dAProvider.updateSelectedDate(timeProvider.currentDateTime);
      } catch (e) {
        print('updateSelectedDate error: $e');
      }

      // try {
      //   await eProvider.loadProfiles();
      //   // await Future.delayed(const Duration(milliseconds: 10));
      // } catch (e) {
      //   print('loadProfiles error: $e');
      // }
      //
      // print('sony:pushToNavigation2');
      //
      // try {
      //   await deviceProvider.loadDevices(FaceLocalData.adminMacId);
      //   // await Future.delayed(const Duration(milliseconds: 10));
      // } catch (e) {
      //   print('loadDevices error: $e');
      // }
      //
      // try {
      //   await leaveProvider.getAllApplication(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('getAllApplication error: $e');
      // }
      print('sony:pushToNavigation: ${FaceLocalData.adminMacId}');

      await eProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);

      try {
        await Future.wait([
          deviceProvider.loadDevices(FaceLocalData.adminMacId).catchError((e) {
            print('loadDevices error: $e');
          }),
          leaveProvider
              .getAllApplication(FaceLocalData.adminMacId)
              .catchError((e) {
            print('getAllApplication error: $e');
          }),
          taskProvider
              .fetchAllTasksFromServer(FaceLocalData.adminMacId)
              .catchError((e) {
            print('get task error: $e');
          }),
          adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId)
              .catchError((e) {
            print('LoadAdmins error: $e');
          }),
          dAProvider.resetOvertimeLoaded().catchError((e) {
            print("afterResetOvertimeLoaded error: $e");
          }),
        ]);
        await Future.delayed(Duration(milliseconds: 20));
        await dAProvider
            .fetchAttendanceByDateAndDevice(
          context,
          macId: FaceLocalData.adminMacId,
          date: formatDateToYMD(dAProvider.selectedDate!),
        );
        // await Future.delayed(Duration(milliseconds: 20));
      } catch (e) {
        print('Unexpected error: $e');
      }
      print('sony:pushToNavigation2');

      try {
        List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication,dAProvider);
        for (var leave in tempAll) {
          final category = leave.leaveCategory.toLowerCase().trim();
          if (sickKeywords.contains(category)) sickLeave++;
          else if (casualKeywords.contains(category)) casualLeave++;
          else if (annualKeywords.contains(category)) annualLeave++;
          else if (maternityKeywords.contains(category)) maternityLeave++;
          else if (paternityKeywords.contains(category)) paternityLeave++;
          else if (bereavementKeywords.contains(category)) bereavementLeave++;
          else if (marriageKeywords.contains(category)) marriageLeave++;
          else if (compensatoryKeywords.contains(category)) compensatoryLeave++;
          else if (unpaidKeywords.contains(category)) unpaidLeave++;
          else if (studyKeywords.contains(category)) studyLeave++;
          else if (emergencyKeywords.contains(category)) emergencyLeave++;
          else if (publicHolidayKeywords.contains(category)) publicHoliday++;
          else if (adoptionKeywords.contains(category)) adoptionLeave++;
          else if (parentalKeywords.contains(category)) parentalLeave++;
          else if (religiousKeywords.contains(category)) religiousLeave++;
          else
          {
            otherLeave++;
            print('leave id : ${leave.employeeId} ${leave.leaveCategory}');
          }
        }
      } catch (e) {
        print('categorizing leaves error: $e');
      }
      print('sony:afterLeaveCount');

      // try {
      //   await dAProvider.fetchAttendanceByDateAndDevice(
      //     context,
      //     macId: FaceLocalData.adminMacId,
      //     date: formatDateToYMD(dAProvider.selectedDate!),
      //   );
      //   await dAProvider.resetOvertimeLoaded();
      //   print("afterResetOvertimeLoaded");
      // } catch (e) {
      //   print('fetchAttendance error: $e');
      // }

      int lateCount = 0;
      try {
        if (dAProvider.presentList.isNotEmpty) {
          for (final employee in eProvider.profiles) {
            if (await dAProvider.checkLateOnNot(employee,context)) {
              lateCount++;
            }
          }
        }
      } catch (e) {
        print('checkLateOnNot error: $e');
      }

      try {
        //debug list
        int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
        homeProvider.updateSelectedDate(timeProvider.currentDateTime);
        await homeProvider.setTotalEmployee(totalValidEmployee);
        await homeProvider.setPresentEmployee(dAProvider.presentList.length);
        await homeProvider.setAbsentEmployee(dAProvider.absentList.length);
        await homeProvider.setLatePunch(lateCount);

        await homeProvider.setSickLeave(sickLeave);
        await homeProvider.setCasualLeave(casualLeave);
        await homeProvider.setAnnualLeave(annualLeave);
        await homeProvider.setOtherLeave(otherLeave);
        await homeProvider.setMaternityLeave(maternityLeave);
        await homeProvider.setPaternityLeave(paternityLeave);
        await homeProvider.setBereavementLeave(bereavementLeave);
        await homeProvider.setMarriageLeave(marriageLeave);
        await homeProvider.setCompensatoryLeave(compensatoryLeave);
        await homeProvider.setUnpaidLeave(unpaidLeave);
        await homeProvider.setStudyLeave(studyLeave);
        await homeProvider.setEmergencyLeave(emergencyLeave);
        await homeProvider.setPublicHoliday(publicHoliday);
        await homeProvider.setAdoptionLeave(adoptionLeave);
        await homeProvider.setParentalLeave(parentalLeave);
        await homeProvider.setReligiousLeave(religiousLeave);
      } catch (e) {
        print("HomeProvider update error: $e");
      }

      // try {
      //
      //   await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('TaskProvider fetch error: $e');
      // }

      // try {
      //   await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('LoadAdmins error: $e');
      // }

      print('sony:endpushToNavigation3');
    } catch (e) {
      print('Unexpected error in pushToAdminNavigationPage: $e');
    }
  }


  Future<void> LocalPushToAdminNavigationPage(BuildContext context) async {
    print('sony:pushToNavigation');

    int sickLeave = 0, casualLeave = 0, annualLeave = 0,
        maternityLeave = 0, paternityLeave = 0, bereavementLeave = 0,
        marriageLeave = 0, compensatoryLeave = 0, unpaidLeave = 0,
        studyLeave = 0, emergencyLeave = 0, publicHoliday = 0,
        adoptionLeave = 0, parentalLeave = 0, religiousLeave = 0,
        otherLeave = 0;
    int earnedLeave = 0;

    final sickKeywords = ['sick', 'sick leave'];
    final casualKeywords = ['casual', 'casual leave'];
    final annualKeywords = ['annual', 'annual leave'];
    final maternityKeywords = ['maternity', 'maternity leave'];
    final paternityKeywords = ['paternity', 'paternity leave'];
    final bereavementKeywords = ['bereavement', 'bereavement leave'];
    final marriageKeywords = ['marriage', 'marriage leave'];
    final compensatoryKeywords = ['compensatory', 'compensatory leave'];
    final unpaidKeywords = ['unpaid', 'unpaid leave'];
    final studyKeywords = ['study', 'study leave'];
    final emergencyKeywords = ['emergency', 'emergency leave'];
    final publicHolidayKeywords = ['public holiday'];
    final adoptionKeywords = ['adoption', 'adoption leave'];
    final parentalKeywords = ['parental', 'parental leave'];
    final earnKeywords = ['earned', 'earned leave'];
    final religiousKeywords = ['religious', 'religious leave'];

    try {
      final timeProvider = Provider.of<TimeProvider>(context, listen: false);
      await timeProvider.initialize();

      final adminManagementProvider =
      Provider.of<AdminManagementProvider>(context,listen:false);
      final dAProvider =
      Provider.of<DailyAttendanceProvider>(context,listen:false);
      final eProvider = Provider.of<EmployeeProvider>(context,listen:false);
      final deviceProvider =
      Provider.of<DeviceManagementProvider>(context,listen:false);
      final leaveProvider =
      Provider.of<LeaveApplicationProvider>(context,listen:false);
      final homeProvider = Provider.of<HomePageProvider>(context,listen:false);
      final navProvider =
      Provider.of<AdminNavigationProvider>(context,listen:false);
      // print('sony:pushToNavigation1');
      final taskProvider =
      Provider.of<TaskProvider>(context,listen:false);
      final deptProvider = Provider.of<DeptDesigProvider>(context, listen: false);

      try{
        deptProvider.loadDepartmentFromApi(macId: FaceLocalData.adminMacId);
      }catch(e)
      {
        print('load dept problem : $e');
      }

      try {
        dAProvider.updateSelectedDate(timeProvider.currentDateTime);
      } catch (e) {
        print('updateSelectedDate error: $e');
      }

      await eProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);

      try {
        await Future.wait([
          deviceProvider.loadDevices(FaceLocalData.adminMacId).catchError((e) {
            print('loadDevices error: $e');
          }),
          leaveProvider
              .getAllApplicationOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('getAllApplication error: $e');
          }),
          taskProvider
              .fetchAllTasksFromOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('get task error: $e');
          }),
          adminManagementProvider.LoadAdminsOffline(FaceLocalData.adminMacId)
              .catchError((e) {
            print('LoadAdmins error: $e');
          }),
          dAProvider.loadOvertimeDataOffline(context,formatDateToYMD(dAProvider.selectedDate!),macID: FaceLocalData.adminMacId).catchError((e) {
            print("afterResetOvertimeLoaded error: $e");
          }),
        ]);
        await Future.delayed(Duration(milliseconds: 20));
        await dAProvider
            .fetchAttendanceByDateAndDeviceOffline(
          context,
          macId: FaceLocalData.adminMacId,
          date: formatDateToYMD(dAProvider.selectedDate!),
        );
        // await Future.delayed(Duration(milliseconds: 20));
      } catch (e) {
        print('Unexpected error: $e');
      }
      // print('sony:pushToNavigation2');

      try {
        List<LeaveApplication> tempAll = _getFilteredApplications(leaveProvider.allEmployeeApllication,dAProvider);
        for (var leave in tempAll) {
          final category = leave.leaveCategory.toLowerCase().trim();
          if (sickKeywords.contains(category)) sickLeave++;
          else if (casualKeywords.contains(category)) casualLeave++;
          else if (annualKeywords.contains(category)) annualLeave++;
          else if (maternityKeywords.contains(category)) maternityLeave++;
          else if (paternityKeywords.contains(category)) paternityLeave++;
          else if (bereavementKeywords.contains(category)) bereavementLeave++;
          else if (marriageKeywords.contains(category)) marriageLeave++;
          else if (compensatoryKeywords.contains(category)) compensatoryLeave++;
          else if (unpaidKeywords.contains(category)) unpaidLeave++;
          else if (studyKeywords.contains(category)) studyLeave++;
          else if (emergencyKeywords.contains(category)) emergencyLeave++;
          else if (publicHolidayKeywords.contains(category)) publicHoliday++;
          else if (adoptionKeywords.contains(category)) adoptionLeave++;
          else if (parentalKeywords.contains(category)) parentalLeave++;
          else if (religiousKeywords.contains(category)) religiousLeave++;
          else if(earnKeywords.contains(category)) earnedLeave++;
          else {
            otherLeave++;
            print('leave id : ${leave.employeeId} ${leave.leaveCategory}');
          }
        }
      } catch (e) {
        print('categorizing leaves error: $e');
      }
      // print('sony:afterLeaveCount');

      // try {
      //   await dAProvider.fetchAttendanceByDateAndDevice(
      //     context,
      //     macId: FaceLocalData.adminMacId,
      //     date: formatDateToYMD(dAProvider.selectedDate!),
      //   );
      //   await dAProvider.resetOvertimeLoaded();
      //   print("afterResetOvertimeLoaded");
      // } catch (e) {
      //   print('fetchAttendance error: $e');
      // }

      int lateCount = 0;
      try {
        if (dAProvider.presentList.isNotEmpty) {
          for (final employee in eProvider.profiles) {
            if (await dAProvider.checkLateOnNot(employee,context)) {
              lateCount++;
            }
          }
        }
      } catch (e) {
        print('checkLateOnNot error: $e');
      }

      try {
        //debug list
        // print('total : ${eProvider.profiles.length} present : ${dAProvider.presentList.length} && absent: ${dAProvider.absentList.length}' );
        int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;
        homeProvider.updateSelectedDate(timeProvider.currentDateTime);
        await homeProvider.setTotalEmployee(totalValidEmployee);
        await homeProvider.setPresentEmployee(dAProvider.presentList.length);
        await homeProvider.setAbsentEmployee(dAProvider.absentList.length);
        await homeProvider.setLatePunch(lateCount);

        await homeProvider.setSickLeave(sickLeave);
        await homeProvider.setCasualLeave(casualLeave);
        await homeProvider.setAnnualLeave(annualLeave);
        await homeProvider.setOtherLeave(otherLeave);
        await homeProvider.setEarnedLeave(earnedLeave);
        await homeProvider.setMaternityLeave(maternityLeave);
        await homeProvider.setPaternityLeave(paternityLeave);
        await homeProvider.setBereavementLeave(bereavementLeave);
        await homeProvider.setMarriageLeave(marriageLeave);
        await homeProvider.setCompensatoryLeave(compensatoryLeave);
        await homeProvider.setUnpaidLeave(unpaidLeave);
        await homeProvider.setStudyLeave(studyLeave);
        await homeProvider.setEmergencyLeave(emergencyLeave);
        await homeProvider.setPublicHoliday(publicHoliday);
        await homeProvider.setAdoptionLeave(adoptionLeave);
        await homeProvider.setParentalLeave(parentalLeave);
        await homeProvider.setReligiousLeave(religiousLeave);
      } catch (e) {
        print("HomeProvider update error: $e");
      }

      // try {
      //
      //   await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('TaskProvider fetch error: $e');
      // }

      // try {
      //   await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
      // } catch (e) {
      //   print('LoadAdmins error: $e');
      // }

      // print('sony:endpushToNavigation3');
    } catch (e) {
      print('Unexpected error in pushToAdminNavigationPage: $e');
    }
  }


  // Future<void> pushToAdminNavigationPage(BuildContext context) async {
  //   print('pushToNavigation');
  //
  //   int sickLeave = 0, casualLeave = 0, annualLeave = 0,
  //       maternityLeave = 0, paternityLeave = 0, bereavementLeave = 0,
  //       marriageLeave = 0, compensatoryLeave = 0, unpaidLeave = 0,
  //       studyLeave = 0, emergencyLeave = 0, publicHoliday = 0,
  //       adoptionLeave = 0, parentalLeave = 0, religiousLeave = 0,
  //       otherLeave = 0;
  //
  //   final sickKeywords = ['sick', 'sick leave'];
  //   final casualKeywords = ['casual', 'casual leave'];
  //   final annualKeywords = ['annual', 'annual leave'];
  //   final maternityKeywords = ['maternity', 'maternity leave'];
  //   final paternityKeywords = ['paternity', 'paternity leave'];
  //   final bereavementKeywords = ['bereavement', 'bereavement leave'];
  //   final marriageKeywords = ['marriage', 'marriage leave'];
  //   final compensatoryKeywords = ['compensatory', 'compensatory leave'];
  //   final unpaidKeywords = ['unpaid', 'unpaid leave'];
  //   final studyKeywords = ['study', 'study leave'];
  //   final emergencyKeywords = ['emergency', 'emergency leave'];
  //   final publicHolidayKeywords = ['public holiday'];
  //   final adoptionKeywords = ['adoption', 'adoption leave'];
  //   final parentalKeywords = ['parental', 'parental leave'];
  //   final religiousKeywords = ['religious', 'religious leave'];
  //
  //   try {
  //     final timeProvider = Provider.of<TimeProvider>(context, listen: false);
  //     await timeProvider.initialize();
  //
  //     final adminManagementProvider =
  //     Provider.of<AdminManagementProvider>(context, listen: false);
  //     final dAProvider =
  //     Provider.of<DailyAttendanceProvider>(context, listen: false);
  //     final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
  //     final deviceProvider =
  //     Provider.of<DeviceManagementProvider>(context, listen: false);
  //     final leaveProvider =
  //     Provider.of<LeaveApplicationProvider>(context, listen: false);
  //     final homeProvider = Provider.of<HomePageProvider>(context, listen: false);
  //     final navProvider =
  //     Provider.of<AdminNavigationProvider>(context, listen: false);
  //     print('pushToNavigation1');
  //
  //     try {
  //       dAProvider.updateSelectedDate(timeProvider.currentDateTime);
  //     } catch (e) {
  //       print('updateSelectedDate error: $e');
  //     }
  //
  //     try {
  //       await eProvider.loadProfiles();
  //       await Future.delayed(const Duration(milliseconds: 50));
  //     } catch (e) {
  //       print('loadProfiles error: $e');
  //     }
  //
  //     print('pushToNavigation2');
  //
  //     try {
  //       await deviceProvider.loadDevices(FaceLocalData.adminMacId);
  //       await Future.delayed(const Duration(milliseconds: 100));
  //     } catch (e) {
  //       print('loadDevices error: $e');
  //     }
  //
  //     try {
  //       await leaveProvider.getAllApplication(FaceLocalData.adminMacId);
  //     } catch (e) {
  //       print('getAllApplication error: $e');
  //     }
  //
  //     try {
  //       for (var leave in leaveProvider.allEmployeeApllication) {
  //         final category = leave.leaveCategory.toLowerCase().trim();
  //         if (sickKeywords.contains(category)) sickLeave++;
  //         else if (casualKeywords.contains(category)) casualLeave++;
  //         else if (annualKeywords.contains(category)) annualLeave++;
  //         else if (maternityKeywords.contains(category)) maternityLeave++;
  //         else if (paternityKeywords.contains(category)) paternityLeave++;
  //         else if (bereavementKeywords.contains(category)) bereavementLeave++;
  //         else if (marriageKeywords.contains(category)) marriageLeave++;
  //         else if (compensatoryKeywords.contains(category)) compensatoryLeave++;
  //         else if (unpaidKeywords.contains(category)) unpaidLeave++;
  //         else if (studyKeywords.contains(category)) studyLeave++;
  //         else if (emergencyKeywords.contains(category)) emergencyLeave++;
  //         else if (publicHolidayKeywords.contains(category)) publicHoliday++;
  //         else if (adoptionKeywords.contains(category)) adoptionLeave++;
  //         else if (parentalKeywords.contains(category)) parentalLeave++;
  //         else if (religiousKeywords.contains(category)) religiousLeave++;
  //         else otherLeave++;
  //       }
  //     } catch (e) {
  //       print('categorizing leaves error: $e');
  //     }
  //
  //     try {
  //       await dAProvider.fetchAttendanceByDateAndDevice(
  //         context,
  //         macId: FaceLocalData.adminMacId,
  //         date: formatDateToYMD(dAProvider.selectedDate!),
  //       );
  //       await dAProvider.resetOvertimeLoaded();
  //       print("afterResetOvertimeLoaded");
  //     } catch (e) {
  //       print('fetchAttendance error: $e');
  //     }
  //
  //     int lateCount = 0;
  //     try {
  //       if (dAProvider.presentList.isNotEmpty) {
  //         for (final employee in eProvider.profiles) {
  //           if (await dAProvider.checkLateOnNot(employee)) {
  //             lateCount++;
  //           }
  //         }
  //       }
  //     } catch (e) {
  //       print('checkLateOnNot error: $e');
  //     }
  //
  //     try {
  //       homeProvider.updateSelectedDate(timeProvider.currentDateTime);
  //       await homeProvider.setTotalEmployee(eProvider.profiles.length);
  //       await homeProvider.setPresentEmployee(dAProvider.presentList.length);
  //       await homeProvider.setAbsentEmployee(dAProvider.absentList.length);
  //       await homeProvider.setLatePunch(lateCount);
  //
  //       await homeProvider.setSickLeave(sickLeave);
  //       await homeProvider.setCasualLeave(casualLeave);
  //       await homeProvider.setAnnualLeave(annualLeave);
  //       await homeProvider.setOtherLeave(otherLeave);
  //       await homeProvider.setMaternityLeave(maternityLeave);
  //       await homeProvider.setPaternityLeave(paternityLeave);
  //       await homeProvider.setBereavementLeave(bereavementLeave);
  //       await homeProvider.setMarriageLeave(marriageLeave);
  //       await homeProvider.setCompensatoryLeave(compensatoryLeave);
  //       await homeProvider.setUnpaidLeave(unpaidLeave);
  //       await homeProvider.setStudyLeave(studyLeave);
  //       await homeProvider.setEmergencyLeave(emergencyLeave);
  //       await homeProvider.setPublicHoliday(publicHoliday);
  //       await homeProvider.setAdoptionLeave(adoptionLeave);
  //       await homeProvider.setParentalLeave(parentalLeave);
  //       await homeProvider.setReligiousLeave(religiousLeave);
  //     } catch (e) {
  //       print("HomeProvider update error: $e");
  //     }
  //
  //     try {
  //       final taskProvider =
  //       Provider.of<TaskProvider>(context, listen: false);
  //       await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
  //     } catch (e) {
  //       print('TaskProvider fetch error: $e');
  //     }
  //
  //     try {
  //       await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
  //     } catch (e) {
  //       print('LoadAdmins error: $e');
  //     }
  //
  //     print('pushToNavigation3');
  //   } catch (e) {
  //     print('Unexpected error in pushToAdminNavigationPage: $e');
  //   }
  // }


  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<bool> checkInternet( ) async {
    return true;

    final url = Uri.parse('${FaceLocalData.apiBase}/admin/admin-info?email=${LocalData.userEmail}');
    // /admin/admin-info?email=sony%40gmail.com

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // print('Data: ${response.body}');
        return true;
      } else {
        print('Request failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error connecting: $e');
    }

    return false;

  }

  Future<void>DissconnectEmployeeSyncWebsocketAndConnectNewOne() async{
    await _connectToEmployeeSyncWebSocket();
  }

  Future<void> _connectToEmployeeSyncWebSocket() async {
    if (!mounted) return;

    final provider =
    Provider.of<AdminNavigationProvider>(context, listen: false);

    // Register a handler to process received notifications
    provider.setEmployeeListSyncHandler((message) async {
      final data = jsonDecode(message);
      final model = NotificationModel.fromJson(data);

      // if (mounted) {
      //   showSuccessPopup(model.content ?? "No body", model.title ?? "No Title");
      // }
    });

    provider.disconnectEmployeeListSyncSocket();

    await Future.delayed(Duration(seconds: 1));

    await provider.connectEmployeeListSyncSocket(macId: FaceLocalData.adminMacId);



    print("_employeeList Sync Websocket: ${provider.isConnectedListSyncService}");
  }

  List<LeaveApplication> _getFilteredApplications(List<LeaveApplication> applications,DailyAttendanceProvider dailyAttendanceProvider) {
    return applications.where((app) {

      // Filter by date if selected
      bool matchesDate = dailyAttendanceProvider.selectedDate == null ||
          _isDateInRange(dailyAttendanceProvider.selectedDate!, app.startDate, app.endDate);
      // print('matchesDate : $matchesDate');

      return matchesDate;
    }).toList();
  }

  bool _isDateInRange(DateTime date, String startStr, String endStr) {
    try {
      if (startStr.isEmpty) return false;
      // print('Is Date in Range check: $date start: $startStr end: $endStr');

      DateTime start = DateTime.parse(startStr);
      DateTime end = endStr.isEmpty ? start : DateTime.parse(endStr);

      // Convert all to "date only" (no time part)
      DateTime checkDate = DateTime(date.year, date.month, date.day);
      DateTime startDate = DateTime(start.year, start.month, start.day);
      DateTime endDate = DateTime(end.year, end.month, end.day);

      // print('Is Date in Range check: $checkDate start: $startDate end: $endDate');

      // Return true if within inclusive range
      return (checkDate.isAtSameMomentAs(startDate) || checkDate.isAfter(startDate)) &&
          (checkDate.isAtSameMomentAs(endDate) || checkDate.isBefore(endDate));
    } catch (e) {
      print('Error in _isDateInRange: $e');
      return false;
    }
  }


}
Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
  final decoded = jsonDecode(jsonResponse);
  // print('decoded: $decoded');
  // print('function: ${decoded['rules']}');\
  final _databaseHelper = faceDatabaseHelper();

  int empId = decoded['empId'];
  // print('currentIdinrules: $empId');
  final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
  // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');

  await _databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
  for (var ruleJson in rulesJson) {
    // print('rulejson type for loop ${ruleJson.runtimeType}');
    // print("ruleJson get from server: $ruleJson");
    // // Assuming ruleJson is a Map<String, dynamic>
    // ruleJson.forEach((key, value) {
    //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
    // });

    RulesModel rulesModel = RulesModel.fromMap(ruleJson);
    await _databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);

  }

  // print('before : ${decoded['holidays']}');
  final holidays = jsonDecode(decoded['holidays']??"[]");
  final generalDays = jsonDecode(decoded['generalDays']??"[]");
  final  replaceDays = jsonDecode(decoded['replaceDays']??"[]");
  final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
  final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
  final timeTables = jsonDecode(decoded['timeTables']??"[]");
  final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
  final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
  final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
  final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
  final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
  final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
  final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
  final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
  final others_leaves = jsonDecode(decoded['o_leaves']??"[]");


  // print('holidays : ${holidays.runtimeType}');

  // Insert holidays
  if (holidays != null) {
    await _databaseHelper.deleteHolidays(empId,macId: macId);
    for (var date in holidays) {
      // print("for loop ${date.runtimeType}");

      await _databaseHelper.insertHoliday(empId, date,macId:macId);


    }
  }

  // Insert general days
  if (generalDays != null) {

    await _databaseHelper.deleteGeneralDay(empId, macId: macId);
    for (var date in generalDays) {

      await _databaseHelper.insertGeneralDay(empId, date,macId: macId);

    }
  }

  // Insert replace days
  // print('replaceDays : $replaceDays');
  if (replaceDays != null) {
    // print('notNull');
    for (var temp in replaceDays) {
      // print('temp: $temp type :${temp.runtimeType}');
      Map<String,dynamic> now={};
      if (temp.length <=25) {
        try {
          now['date'] = DateTime.parse(temp).toIso8601String();
        } catch (e) {
          continue;
        }
      } else {
        now = jsonDecode(temp);
      }

      // print('now in: $now } ');
      // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
      // print('rdate type: ${now['rdate']}');
      // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
      // // Check if 'rdate' is a string or DateTime

      int tempId = int.tryParse(now['empId'].toString()) ?? empId;

      await _databaseHelper.insertReplaceDay(
        tempId,
        now['date'],
        rdate: now['rdate'] ?? "",
        macId: macId,

      );

    }
  }

  // print('punchDocuments prev : $punchDocuments');

  if(punchDocuments!=null)
  {
    for(var data in punchDocuments)
    {
      // print('rawData : $data');
      Map<String,dynamic> nowData = jsonDecode(data);
      // print('nowPunchDocument: $nowData');
      await _databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
          nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);

    }
  }

  // print("latePunchDocuments : $latePunchDocuments");
  if(latePunchDocuments!=null)
  {
    for(var data in latePunchDocuments)
    {
      Map<String,dynamic> nowData = jsonDecode(data);
      // print('nowPunchDocument: $nowData');
      await _databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);

    }
  }

  if(timeTables!=null)
  {
    await _databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
    for(var data in timeTables)
    {
      Map<String,dynamic> nowData = jsonDecode(data);
      // print('nowPunchDocument: $nowData');

      await _databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);

    }
  }

  // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}

  if(maternity_leaves!=null)
  {
    for(var data in maternity_leaves)
    {
      Map<String,dynamic> now = jsonDecode(data);


      await _databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);

    }
  }

  if(marriage_leaves!=null)
  {
    for(var data in marriage_leaves)
    {
      Map<String,dynamic> now = jsonDecode(data);


      await _databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);

    }
  }

  if(paternity_leaves!=null)
  {
    for(var data in paternity_leaves)
    {
      Map<String,dynamic> now = jsonDecode(data);


      await _databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);

    }
  }

  if(sick_leaves!=null)
  {

    for(var data in sick_leaves)
    {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing sick leave data for empId: $empId');

      try {
        // Step 1: Decode the data
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Step 1: Decoded data successfully');
        print('  Raw data: $now');
        print('  Type: ${now.runtimeType}');

        // Step 2: Extract date field
        dynamic dateMap = now['date'];
        print('\n✓ Step 2: Extracted date field');
        print('  Initial dateMap: $dateMap');
        print('  Initial type: ${dateMap.runtimeType}');
        print('  Is null? ${dateMap == null}');

        // Step 3: Handle if dateMap is a string (needs to be decoded)
        if (dateMap != null && dateMap is! Map && dateMap is String) {
          print('\n✓ Step 3: dateMap is a String,$dateMap attempting to decode...');
          try {
            dateMap = jsonDecode(dateMap);
            print('  Decoded successfully: $dateMap');
            print('  New type: ${dateMap.runtimeType}');
          } catch (decodeError) {
            print('  ✗ Failed to decode dateMap string: $decodeError');
            print('  Original string: "$dateMap"');
            print('####');

            // throw Exception('Failed to decode date string: $decodeError');
          }
        }

        // Step 4: Convert Map to string map and then to JSON string
        if (dateMap is Map) {
          print('\n✓ Step 4: dateMap is a Map, converting to string map...');

          final stringMap = dateMap.map((key, value) {
            String keyStr = key.toString();
            String valueStr = value.toString();
            print('    Mapping: "$key" (${key.runtimeType}) => "$keyStr" | "$value" (${value.runtimeType}) => "$valueStr"');
            return MapEntry(keyStr, valueStr);
          });

          print('  String map created: $stringMap');

          // Convert to JSON encoded string
          dateMap = jsonEncode(stringMap);
          print('  JSON encoded: $dateMap');
          print('  Final dateMap type: ${dateMap.runtimeType}');
        } else if (dateMap == null) {
          print('\n✗ Step 4: WARNING - dateMap is null!');
          dateMap = jsonEncode({});  // Set to empty JSON object
          print('  Set to empty JSON: $dateMap');
        } else {
          print('\n✗ Step 4: WARNING - dateMap is neither Map nor null!');
          print('  Unexpected type: ${dateMap.runtimeType}');
          print('  Value: $dateMap');
        }

        // Step 5: Extract and convert deductDay and deductMoney
        print('\n✓ Step 5: Extracting deductDay and deductMoney...');
        print('  Raw deductDay: ${now['deductDay']} (${now['deductDay'].runtimeType})');
        print('  Raw deductMoney: ${now['deductMoney']} (${now['deductMoney'].runtimeType})');

        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";

        print('  Converted deductDay: "$deductDay" (${deductDay.runtimeType})');
        print('  Converted deductMoney: "$deductMoney" (${deductMoney.runtimeType})');

        // Step 6: Call database function
        print('\n✓ Step 6: Calling createOrUpdateSickLeaveDay...');
        print('  Parameters:');
        print('    empId: $empId');
        print('    dateMap: $dateMap');
        print('    deductDay: $deductDay');
        print('    deductMoney: $deductMoney');
        print('    macId: $macId');

        await _databaseHelper.createOrUpdateSickLeaveDay(
            empId, dateMap, deductDay, deductMoney,
            macId: macId);

        print('✓✓✓ SUCCESS for empId: $empId');

      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in sickLeave processing for empId: $empId');
        print('Error: $e');
        print('Stack trace: $stackTrace');
        print('Raw data that caused error: $data');
        print('####');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
    // for(var data in sick_leaves)
    // {
    //   Map<String,dynamic> now = jsonDecode(data);
    //
    //   print('sick $empId now : $now ${now.runtimeType} ${now['date']} ${now['date'].runtimeType}');
    //   try {
    //     dynamic dateMap = now['date'];
    //
    //     if (dateMap is! Map && dateMap is String) {
    //       dateMap = jsonDecode(dateMap);
    //     }
    //     if (dateMap is Map) {
    //       final stringMap = dateMap.map((key, value) {
    //         return MapEntry(key.toString(), value.toString());
    //       });
    //
    //       // Debug print
    //       stringMap.forEach((key, value) {
    //         print('  Key   : $key | type = ${key.runtimeType}');
    //         print('  Value : $value | type = ${value.runtimeType}');
    //       });
    //       dateMap = stringMap;
    //     }
    //
    //
    //     await _databaseHelper.createOrUpdateSickLeaveDay(
    //         empId, now['date'], now['deductDay'] ?? "0", now['deductMoney'] ?? "0",
    //         macId: macId);
    //     print("success sick: $empId now : $now ${now.runtimeType}");
    //   } catch (e) {
    //     print('sickLeave: $e');
    //   }
    // }
  }

  // ==================== CASUAL LEAVES ====================
  if(casual_leaves != null) {
    for(var data in casual_leaves) {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing CASUAL leave for empId: $empId');

      try {
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Decoded data: $now');

        // Process date field
        dynamic dateMap = now['date'];
        print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

        if (dateMap != null && dateMap is! Map && dateMap is String) {
          dateMap = jsonDecode(dateMap);
          print('  Decoded string to map: $dateMap');
        }

        if (dateMap is Map) {
          final stringMap = dateMap.map((key, value) {
            return MapEntry(key.toString(), value.toString());
          });
          dateMap = jsonEncode(stringMap);
          print('  Converted to JSON string: $dateMap');
        } else if (dateMap == null) {
          dateMap = jsonEncode({});
          print('  WARNING: dateMap was null, set to empty JSON');
        }

        // Convert to strings
        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";
        print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

        await _databaseHelper.createOrUpdateCasualLeaveDay(
            empId, dateMap, deductDay, deductMoney, macId: macId);

        print('✓✓✓ SUCCESS - Casual leave saved');
      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in casual leave: $e');
        print('Stack trace: $stackTrace');
        print('Raw data: $data');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
  }

// ==================== EARNED LEAVES ====================
  if(earn_leaves != null) {
    for(var data in earn_leaves) {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing EARNED leave for empId: $empId');

      try {
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Decoded data: $now');

        // Process date field
        dynamic dateMap = now['date'];
        print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

        if (dateMap != null && dateMap is! Map && dateMap is String) {
          dateMap = jsonDecode(dateMap);
          print('  Decoded string to map: $dateMap');
        }

        if (dateMap is Map) {
          final stringMap = dateMap.map((key, value) {
            return MapEntry(key.toString(), value.toString());
          });
          dateMap = jsonEncode(stringMap);
          print('  Converted to JSON string: $dateMap');
        } else if (dateMap == null) {
          dateMap = jsonEncode({});
          print('  WARNING: dateMap was null, set to empty JSON');
        }

        // Convert to strings
        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";
        print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

        await _databaseHelper.createOrUpdateEarnedLeaveDay(
            empId, dateMap, deductDay, deductMoney, macId: macId);

        print('✓✓✓ SUCCESS - Earned leave saved');
      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in earned leave: $e');
        print('Stack trace: $stackTrace');
        print('Raw data: $data');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
  }

// ==================== WITHOUT PAY LEAVES ====================
  if(without_leaves != null) {
    for(var data in without_leaves) {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing WITHOUT PAY leave for empId: $empId');

      try {
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Decoded data: $now');

        // Process date field
        dynamic dateMap = now['date'];
        print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

        if (dateMap != null && dateMap is! Map && dateMap is String) {
          dateMap = jsonDecode(dateMap);
          print('  Decoded string to map: $dateMap');
        }

        if (dateMap is Map) {
          final stringMap = dateMap.map((key, value) {
            return MapEntry(key.toString(), value.toString());
          });
          dateMap = jsonEncode(stringMap);
          print('  Converted to JSON string: $dateMap');
        } else if (dateMap == null) {
          dateMap = jsonEncode({});
          print('  WARNING: dateMap was null, set to empty JSON');
        }

        // Convert to strings
        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";
        print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

        await _databaseHelper.createOrUpdateWithoutPayLeaveDay(
            empId, dateMap, deductDay, deductMoney, macId: macId);

        print('✓✓✓ SUCCESS - Without pay leave saved');
      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in without pay leave: $e');
        print('Stack trace: $stackTrace');
        print('Raw data: $data');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
  }

// ==================== REST LEAVES ====================
  if(rest_leaves != null) {
    for(var data in rest_leaves) {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing REST leave for empId: $empId');

      try {
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Decoded data: $now');

        // Process date field
        dynamic dateMap = now['date'];
        print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

        if (dateMap != null && dateMap is! Map && dateMap is String) {
          dateMap = jsonDecode(dateMap);
          print('  Decoded string to map: $dateMap');
        }

        if (dateMap is Map) {
          final stringMap = dateMap.map((key, value) {
            return MapEntry(key.toString(), value.toString());
          });
          dateMap = jsonEncode(stringMap);
          print('  Converted to JSON string: $dateMap');
        } else if (dateMap == null) {
          dateMap = jsonEncode({});
          print('  WARNING: dateMap was null, set to empty JSON');
        }

        // Convert to strings
        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";
        print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

        await _databaseHelper.createOrUpdateRestLeaveDay(
            empId, dateMap, deductDay, deductMoney, macId: macId);

        print('✓✓✓ SUCCESS - Rest leave saved');
      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in rest leave: $e');
        print('Stack trace: $stackTrace');
        print('Raw data: $data');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
  }

// ==================== OTHER LEAVES ====================
  if(others_leaves != null) {
    for(var data in others_leaves) {
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('Processing OTHER leave for empId: $empId');

      try {
        Map<String,dynamic> now = jsonDecode(data);
        print('✓ Decoded data: $now');

        // Process date field
        dynamic dateMap = now['date'];
        print('  Initial dateMap: $dateMap (${dateMap.runtimeType})');

        if (dateMap != null && dateMap is! Map && dateMap is String) {
          dateMap = jsonDecode(dateMap);
          print('  Decoded string to map: $dateMap');
        }

        if (dateMap is Map) {
          final stringMap = dateMap.map((key, value) {
            return MapEntry(key.toString(), value.toString());
          });
          dateMap = jsonEncode(stringMap);
          print('  Converted to JSON string: $dateMap');
        } else if (dateMap == null) {
          dateMap = jsonEncode({});
          print('  WARNING: dateMap was null, set to empty JSON');
        }

        // Convert to strings
        String deductDay = now['deductDay']?.toString() ?? "0";
        String deductMoney = now['deductMoney']?.toString() ?? "0";
        print('  deductDay: "$deductDay", deductMoney: "$deductMoney"');

        await _databaseHelper.createOrUpdateOtherLeaveDay(
            empId, dateMap, deductDay, deductMoney, macId: macId);

        print('✓✓✓ SUCCESS - Other leave saved');
      } catch (e, stackTrace) {
        print('✗✗✗ ERROR in other leave: $e');
        print('Stack trace: $stackTrace');
        print('Raw data: $data');
      }
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    }
  }

  // if(casual_leaves!=null)
  // {
  //   for(var data in casual_leaves)
  //   {
  //     Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await _databaseHelper.createOrUpdateCasualLeaveDay(empId, now['date'], now['deductDay']??"0", now['deductMoney']??"0",
  //           macId: macId);
  //
  //   }
  // }
  //
  // if(earn_leaves!=null)
  // {
  //   for(var data in earn_leaves)
  //   {
  //     Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await _databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //   }
  // }
  //
  // // print("withoutLeaves  : $without_leaves");
  // if(without_leaves!=null)
  // {
  //   for(var data in without_leaves)
  //   {
  //     Map<String,dynamic> now = jsonDecode(data);
  //
  //       await _databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //   }
  // }
  // // print("rest leaves  : $rest_leaves");
  //
  //
  // if(rest_leaves!=null)
  // {
  //   for(var data in rest_leaves)
  //   {
  //     Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await _databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //   }
  // }
  //
  // if(others_leaves!=null)
  // {
  //   for(var data in others_leaves)
  //   {
  //     Map<String,dynamic> now = jsonDecode(data);
  //
  //
  //       await _databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay']??"0",now['deductMoney']??"0",macId: macId);
  //
  //   }
  // }
  // print('complete punch works;00');
}

// Future<void> syncEmployeeConfigRulesToLocal(String jsonResponse,{required bool fromAdminNavigation,required String macId}) async {
//   final faceDatabaseHelper _databaseHelper = faceDatabaseHelper();
//   final decoded = jsonDecode(jsonResponse);
//   // print('decoded: $decoded');
//   // print('function: ${decoded['rules']}');
//
//   int empId = decoded['empId'];
//   // print('currentIdinrules: $empId');
//   final List<dynamic> rulesJson = jsonDecode(decoded['rules']);
//   // print('rulesJson: $rulesJson and type: ${rulesJson.runtimeType}');
//
//   await _databaseHelper.deleteAllRulesForEmployee(empId, macId: macId);
//   for (var ruleJson in rulesJson) {
//     // print('rulejson type for loop ${ruleJson.runtimeType}');
//     // print("ruleJson get from server: $ruleJson");
//     // // Assuming ruleJson is a Map<String, dynamic>
//     // ruleJson.forEach((key, value) {
//     //   print('Key: $key, Value: $value, Type: ${value.runtimeType}');
//     // });
//
//     RulesModel rulesModel = RulesModel.fromMap(ruleJson);
//     await _databaseHelper.insertOrUpdateRule(rulesModel.toMap(),macId: macId);
//
//   }
//
//   // print('before : ${decoded['holidays']}');
//   final holidays = jsonDecode(decoded['holidays']);
//   final generalDays = jsonDecode(decoded['generalDays']);
//   final  replaceDays = jsonDecode(decoded['replaceDays']);
//   final punchDocuments = jsonDecode(decoded['punchDocuments']??"[]");
//   final latePunchDocuments = jsonDecode(decoded['latePunchDocuments']??"[]");
//   final timeTables = jsonDecode(decoded['timeTables']??"[]");
//   final maternity_leaves = jsonDecode(decoded['m_leaves']??"[]");
//   final marriage_leaves = jsonDecode(decoded['mar_leaves']??"[]");
//   final paternity_leaves = jsonDecode(decoded['p_leaves']??"[]");
//   final sick_leaves = jsonDecode(decoded['s_leaves']??"[]");
//   final casual_leaves = jsonDecode(decoded['c_leaves']??"[]");
//   final earn_leaves = jsonDecode(decoded['e_leaves']??"[]");
//   final without_leaves = jsonDecode(decoded['w_leaves']??"[]");
//   final rest_leaves = jsonDecode(decoded['r_leaves']??"[]");
//   final others_leaves = jsonDecode(decoded['o_leaves']??"[]");
//
//
//   // print('holidays : ${holidays.runtimeType}');
//
//   // Insert holidays
//   if (holidays != null) {
//     await _databaseHelper.deleteHolidays(empId,macId: macId);
//     for (var date in holidays) {
//       // print("for loop ${date.runtimeType}");
//
//       await _databaseHelper.insertHoliday(empId, date,macId:macId);
//
//
//     }
//   }
//
//   // Insert general days
//   if (generalDays != null) {
//
//     await _databaseHelper.deleteGeneralDay(empId, macId: macId);
//     for (var date in generalDays) {
//
//       await _databaseHelper.insertGeneralDay(empId, date,macId: macId);
//
//     }
//   }
//
//   // Insert replace days
//   // print('replaceDays : $replaceDays');
//   if (replaceDays != null) {
//     // print('notNull');
//     for (var temp in replaceDays) {
//       // print('temp: $temp type :${temp.runtimeType}');
//       Map<String,dynamic> now={};
//       if (temp.length <=25) {
//         try {
//           now['date'] = DateTime.parse(temp).toIso8601String();
//         } catch (e) {
//           continue;
//         }
//       } else {
//         now = jsonDecode(temp);
//       }
//
//       // print('now in: $now } ');
//       // print('date type: ${now['date'].runtimeType}');  // Check if 'date' is a string or DateTime
//       // print('rdate type: ${now['rdate']}');
//       // print('empId type: ${now['empId']}');  // Check if 'empId' is a string, int, or something else
//       // // Check if 'rdate' is a string or DateTime
//
//       int tempId = int.tryParse(now['empId'].toString()) ?? empId;
//
//       await _databaseHelper.insertReplaceDay(
//         tempId,
//         now['date'],
//         rdate: now['rdate'] ?? "",
//         macId: macId,
//
//       );
//
//     }
//   }
//
//   // print('punchDocuments prev : $punchDocuments');
//
//   if(punchDocuments!=null)
//   {
//     for(var data in punchDocuments)
//     {
//       // print('rawData : $data');
//       Map<String,dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//       await _databaseHelper.insertOrUpdatePunchDocument(nowData['empId'],
//           nowData['date'], nowData['image_path'], nowData['CutSalary'],macId: macId);
//
//     }
//   }
//
//   // print("latePunchDocuments : $latePunchDocuments");
//   if(latePunchDocuments!=null)
//   {
//     for(var data in punchDocuments)
//     {
//       Map<String,dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//       await _databaseHelper.insertOrUpdateLatePunchDocument(nowData,macId: macId);
//
//     }
//   }
//
//   if(timeTables!=null)
//   {
//     await _databaseHelper.deleteAllSpecialForEmployee(empId: empId.toString(),macId: macId);
//     for(var data in timeTables)
//     {
//       Map<String,dynamic> nowData = jsonDecode(data);
//       // print('nowPunchDocument: $nowData');
//
//       await _databaseHelper.insertOrUpdateSpecialOne(nowData,macId: macId);
//
//     }
//   }
//
//   // {"date":"2025-09-10T00:00:00.000","start":null,"end":null}
//
//   if(maternity_leaves!=null)
//   {
//     for(var data in maternity_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.insertMaternalLeaveDay(empId,now['date'],macId: macId);
//
//     }
//   }
//
//   if(marriage_leaves!=null)
//   {
//     for(var data in marriage_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.insertMarriageLeaveDay(empId,now['date'],macId: macId);
//
//     }
//   }
//
//   if(paternity_leaves!=null)
//   {
//     for(var data in paternity_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.insertPaternalLeaveDay(empId,now['date'],macId: macId);
//
//     }
//   }
//
//   if(sick_leaves!=null)
//   {
//     for(var data in sick_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.createOrUpdateSickLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//     }
//   }
//
//   if(casual_leaves!=null)
//   {
//     for(var data in casual_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateCasualLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//
//     }
//   }
//
//   if(earn_leaves!=null)
//   {
//     for(var data in earn_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.createOrUpdateEarnedLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//     }
//   }
//
//   // print("withoutLeaves  : $without_leaves");
//   if(without_leaves!=null)
//   {
//     for(var data in without_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//       await _databaseHelper.createOrUpdateWithoutPayLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//     }
//   }
//   // print("rest leaves  : $rest_leaves");
//
//
//   if(rest_leaves!=null)
//   {
//     for(var data in rest_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.createOrUpdateRestLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//     }
//   }
//
//   if(others_leaves!=null)
//   {
//     for(var data in others_leaves)
//     {
//       Map<String,dynamic> now = jsonDecode(data);
//
//
//       await _databaseHelper.createOrUpdateOtherLeaveDay(empId,now['date'],now['deductDay'],now['deductMoney'],macId: macId);
//
//     }
//   }
//   // print('complete punch works;00');
// }

// Future<void> callIsolateForEmployeeList({required String macId}) async {
//   final faceDatabaseHelper _databaseHelper = faceDatabaseHelper();
//
//   List<Employee> allEmployeesForThisMac = await startEmployeeListSync(macId: macId);
//   if (allEmployeesForThisMac.isNotEmpty) {
//     UserDatabase userDatabase = UserDatabase();
//
//     // for(final emp in allEmployeesForThisMac) {
//     //
//     //   await userDatabase.insertOrUpdateUserWithoutSync(emp.toMap());
//     //
//     // }
//     for (int i = 0; i < allEmployeesForThisMac.length; i += 25) {
//       final batch = allEmployeesForThisMac.skip(i).take(25).toList();
//
//       await Future.wait(batch.map((user) async {
//         // print('test empId : ${user.employeeId}');
//         await userDatabase.insertOrUpdateUserWithoutSync(user.toMap());
//
//         final String? userPayPeriod = user.payPeriod;
//         final String? userEmployeeConfigRules = user.salaryRules;
//
//         if (userPayPeriod != null && userPayPeriod != "999") {
//           // print('Before decodedPayperiod: $userPayPeriod');
//
//           final decodedPayPeriod = jsonDecode(userPayPeriod);
//           // print('decodedPayperiod: $decodedPayPeriod');
//
//           await _databaseHelper.insertOrUpdateEmployee(decodedPayPeriod,macId: macId);
//
//         }
//         if (userEmployeeConfigRules != null &&
//             userEmployeeConfigRules != "999") {
//           await syncEmployeeConfigRulesToLocal(userEmployeeConfigRules,fromAdminNavigation: true,macId: macId);
//         }
//       }));
//
//
//     }
//   }
// }


