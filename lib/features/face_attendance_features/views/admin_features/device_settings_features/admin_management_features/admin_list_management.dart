import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/admin_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/admin_manage_guide_page.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../database/admin_as_employee_database.dart';
import '../../../../database/admin_notification_db_helper.dart';
import '../../../../database/currentEmployeeattendance_database.dart';
import '../../../../database/currentemployeedatabase.dart';
import '../../../../database/device_database.dart';
import '../../../../database/facedatabasehelper.dart';
import '../../../../database/notification_db_helper.dart';
import '../../../../database/userdatabase.dart';
import '../../../../models/admin_model.dart';
import '../../../../models/device_model.dart';
import '../../../../provider/admin_navigation_provider.dart';
import '../../../../provider/daily_attendance_provider.dart';
import '../../../../provider/device_management_provider.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../provider/home_page_provider.dart';
import '../../../../provider/leave_application_provider.dart';
import '../../../../provider/task_provider.dart';
import '../../../../provider/time_provider.dart';
import 'admin_detials_screen.dart';

class AdminListManagement extends StatefulWidget {
  const AdminListManagement({Key? key}) : super(key: key);

  @override
  State<AdminListManagement> createState() => _AdminListManagementState();
}

class _AdminListManagementState extends State<AdminListManagement> {
  bool _isSelectionMode = false;
  Set<int> _selectedAdminIds = <int>{};
  bool searchingForDevice = false;
  StreamSubscription? _scanSubscription;
  final List<ScanResult> _scanResults = [];
  static const int SCAN_TIMEOUT_SECONDS = 6;
  static const String DEVICE_SEARCH_KEY = "";
  final targetDeviceName = FaceLocalData.adminMacId;
  bool btnLoading = false;
  List<int> ReadValue = [];
  var tryConnectTimes = 0;
  bool foundTargetDevice = false;
  final passwordController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadAdmins();
    });
  }

  Future<void> loadAdmins() async {
    final adminProvider = Provider.of<AdminManagementProvider>(context, listen: false);
    await adminProvider.LoadAdminsOffline(FaceLocalData.adminMacId);
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedAdminIds.clear();
      }
    });
  }

  void _selectAll(AdminManagementProvider provider) {
    setState(() {
      if (_selectedAdminIds.length == provider.admins.length) {
        _selectedAdminIds.clear();
      } else {
        _selectedAdminIds = provider.admins.map((admin) => admin.id!).toSet();
      }
    });
  }

  void _deleteSelectedAdmins(AdminManagementProvider provider) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with question mark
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

                // Title text
                Text(
                  '${AppLocalizations.of(context)!.areYouSure}?',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                    fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                    color: DColors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // Description text
                Text(
                  '${AppLocalizations.of(context)!.areYouSureYouWantToDelete} ${_selectedAdminIds.length} ${AppLocalizations.of(context)!.adminsCannotBeUndone}.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                    fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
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
                        onPressed: () async {
                          setState(() {
                            searchingForDevice = true;
                          });
                          Navigator.of(context).pop();
                          await firstNeedToConnectDevice(provider);
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: DColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(width: 1, color: DColors.primary),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ).copyWith(
                          side: MaterialStateProperty.all(
                            BorderSide(width: 1, color: DColors.primary),
                          ),
                        ),
                        child: Text(AppLocalizations.of(context)!.remove),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: DColors.primary.withOpacity(0.1),
                          foregroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child:  Text(AppLocalizations.of(context)!.cancel),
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
  }

  Future<void> _refreshAdmins(AdminManagementProvider provider) async {
    setState(() {
      searchingForDevice = true;
    });
    try {
      await provider.LoadAdmins(FaceLocalData.adminMacId);
      if (mounted) {
        DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.adminListRefreshed);
      }
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToRefresh);
    } finally {
      setState(() {
        searchingForDevice = false;
      });
    }
  }

  Future<void> firstNeedToConnectDevice(AdminManagementProvider provider) async {
    await SearchDeviceAndConnect(provider);
  }

  Future<void> disconnectAllBluetoothDevices() async {
    try {
      // Get all currently connected devices
      List<BluetoothDevice> connectedDevices = await FlutterBluePlus.connectedDevices;

      if (connectedDevices.isEmpty) {
        print("No connected devices found.");
        return;
      }

      for (BluetoothDevice device in connectedDevices) {
        try {
          BluetoothConnectionState connectionState = await device.connectionState.first;

          if (connectionState == BluetoothConnectionState.connected) {
            print("Disconnecting from: ${device.platformName} (${device.remoteId})");
            await device.disconnect();
            print("Disconnected from: ${device.platformName}");
          } else {
            print("${device.platformName} is already disconnected.");
          }
        } catch (deviceError) {
          print("Error disconnecting from ${device.platformName}: $deviceError");
        }
      }
    } catch (e) {
      print("Error while disconnecting devices: $e");
    }
  }

  Future<void> SearchDeviceAndConnect(AdminManagementProvider provider) async {
    await disconnectAllBluetoothDevices();

    _scanResults.clear();
    try {
      // 🔌 Check Bluetooth state first
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

      while (state != BluetoothAdapterState.on) {
        // Request user to enable Bluetooth
        await FlutterBluePlus.turnOn();

        //  Wait a little and re-check if user turned it on
        await Future.delayed(Duration(seconds: 2));
        state = await FlutterBluePlus.adapterState.first;

        if (state != BluetoothAdapterState.on) {
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.bluetoothMustBeEnabled}.");
          return;
        }
      }

      // Cancel any previous scan subscription
      await _scanSubscription?.cancel();
      await Future.delayed(Duration(seconds: 1));

      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: SCAN_TIMEOUT_SECONDS),
      );

      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) async {
          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';


            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);


            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (deviceName.toUpperCase().contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults.any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                _scanResults.add(result);

                if (deviceId.trim() == targetDeviceName) {
                  foundTargetDevice = true;
                  print('found Device :${deviceId.trim()}');

                  await _cleanupScan();

                  await _onConnectPressed(result.device, provider);

                  return;
                } else {
                  print('else Device : ${deviceId.trim()} target: ${targetDeviceName}');
                }
              }
            }
          }

          if (mounted) setState(() {});
        },
        onError: (error) async {
          debugPrint("Scan error: $error");
          await _cleanupScan();
        },
        onDone: () {
          debugPrint("Scan completed");
          if (!mounted) {
            return;
          }
        },
      );

      await Future.delayed(Duration(seconds: SCAN_TIMEOUT_SECONDS));
      if (!foundTargetDevice) {
        setState(() {
          searchingForDevice = false;
          _scanSubscription?.cancel();
          _scanSubscription = null;
          _cleanupScan();
        });

        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourDeviceNotFound);
      }
    } catch (e) {
      debugPrint("Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.bluetoothError);
    }
  }

  String getMacAddressFromManufacturerData(Map<int, List<int>> manuData) {
    if (manuData.isEmpty) {
      return "null";
    }

    final key = manuData.keys.first;
    final bytes = manuData[key];

    // print('key: $key and bytes : $bytes');
    if (bytes == null || bytes.length < 4) {
      // Minimum 6 bytes for MAC
      return "null";
    }

    // Convert to continuous hex string (little-endian company ID)
    final companyId = key.toRadixString(16).padLeft(4, '0');
    final hexBytes = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    // Reconstruct full data (7d8f638468a4 format)
    final fullHex = '${companyId.substring(2)}${companyId.substring(0, 2)}$hexBytes';
    // print("fullHex :$fullHex");
    // Format as MAC address (take from index 2, then every 2 chars with _)
    if (fullHex.length < 12) {
      // Need at least 6 bytes (12 hex chars)
      return "null";
    }

    final formattedData = <String>[];

    for (int i = 0; i < fullHex.length; i += 2) {
      if (i + 2 <= fullHex.length) {
        formattedData.add(fullHex.substring(i, i + 2));
      }
    }
    return formattedData.join('_');
  }

  String convertMacIdToUnderscoreFormat(String macId) {
    return macId.toLowerCase().replaceAll(':', '_');
  }

  Future<void> _cleanupScan() async {
    try {
      await FlutterBluePlus.stopScan();
      await _scanSubscription?.cancel();
      _scanSubscription = null;
    } catch (e) {
      debugPrint("Error cleaning up scan: $e");
    }
  }

  Future<void> _onConnectPressed(BluetoothDevice device, AdminManagementProvider provider, {int retryCount = 0}) async {
    print('Try To _onConnectPressed');
    const int maxRetries = 10;
    if (retryCount >= maxRetries) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
      return;
    }

    try {
      await device.connect();
      BluetoothConstants.connectedDevice = device;

      setState(() {});
      checkPasswordDialog(context, device, provider);
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      List<int> commandBytes = [0x00];
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
    } catch (e) {
      await Future.delayed(Duration(seconds: 2), () {
        _onConnectPressed(device, provider, retryCount: retryCount + 1);
      });
    }
  }

  void checkPasswordDialog(BuildContext context, BluetoothDevice device, AdminManagementProvider provider) {
    final formKey = GlobalKey<FormState>();

    bool _isPasswordVisible = false;
    BluetoothConstants.connectedDevice = device;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                  child: Text(
                    AppLocalizations.of(context)!.enterPassword,
                    style: Theme.of(context).textTheme.titleSmall,
                  )),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: DColors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: <Widget>[
                          TextFormField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior: FloatingLabelBehavior.never,
                              labelText: AppLocalizations.of(context)!.password,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!.enterPassword;
                              }
                              if (value.length != 6) {
                                return AppLocalizations.of(context)!.lengthMustBe6;
                              }
                              return null;
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CancelButton(
                        height: 44.h,
                        onPressed: () {
                          BluetoothConstants.connectedDevice!.disconnect();
                          searchingForDevice = false;
                          setState(() {});
                          Navigator.pop(context);
                        },
                        tittle: AppLocalizations.of(context)!.cancel,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Flexible(
                      child: PrimaryButton(
                          isLoading: btnLoading,
                          height: 44.h,
                          onPressed: () async {
                            tryConnectTimes = 0;
                            if (formKey.currentState!.validate()) {
                              if (mounted) {
                                setState(() {
                                  btnLoading = true;
                                });
                                print('btnloadingStarted');
                              }

                              try {
                                String password = passwordController.text;
                                List<int> passwordBytes = password.split('').map(int.parse).toList();
                                ReadValue = [];

                                await SendPasswordToConnect(device, passwordBytes,provider);

                                // if (ReadValue.last == 0) {
                                //   final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
                                //   Navigator.pop(context);
                                //   CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.deleting}...');
                                //
                                //   print('password right');
                                //   this.setState(() {
                                //     searchingForDevice = false;
                                //   });
                                //
                                //   print('$searchingForDevice');
                                //
                                //   List<AdminModel> adminModels =
                                //       provider.admins.where((admin) => _selectedAdminIds.contains(admin.id)).toList();
                                //   _toggleSelectionMode();
                                //
                                //   print('comhere:-1');
                                //   await provider.RemoveThisAdminToThisDevice(adminModels, FaceLocalData.adminMacId);
                                //   print('comhere: 0');
                                //
                                //   print('faceLocalData.isCurrentAdmin: ${FaceLocalData.isCurrentAdmin}');
                                //   if (FaceLocalData.isCurrentAdmin) {
                                //     print('comhere:0.1:');
                                //     print('comhere:0.2: ${deviceProvider.deviceList.length}');
                                //     print('comhere:0.3: ${deviceProvider.deviceList}');
                                //     bool onlyCurrentOne =
                                //         deviceProvider.deviceList.any((e) => e.macAddress == FaceLocalData.adminMacId);
                                //
                                //     if (deviceProvider.deviceList.isEmpty ||
                                //         (deviceProvider.deviceList.length == 1 && onlyCurrentOne)) {
                                //       print('comehere:1');
                                //       await Future.delayed(Duration(seconds: 2));
                                //       print('comehere:2');
                                //       print('comehere:3');
                                //
                                //       return;
                                //     } else {
                                //       try {
                                //         await localSaving(deviceProvider.deviceList[0]);
                                //         deviceProvider.setActiveDeviceByMac(deviceProvider.deviceList[0].macAddress!);
                                //         await pushToAdminNavigationPage(context);
                                //         Navigator.pop(context);
                                //         DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.deviceActivatedSuccessfully, icon: 0);
                                //       } catch (e) {
                                //         DSnackBar.errorSnackBar(
                                //             title: AppLocalizations.of(context)!.failedToActivateDevice);
                                //       }
                                //     }
                                //
                                //     FaceLocalData.isCurrentAdmin = false;
                                //   } else {
                                //     if (!mounted) {
                                //       return;
                                //     }
                                //     Navigator.pop(context);
                                //
                                //     DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.adminDeletedSuccessfully}.');
                                //   }
                                // } else {
                                //   if (!mounted) {
                                //     return;
                                //   }
                                //   setState(() {
                                //     btnLoading = false;
                                //   });
                                //   DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
                                // }
                              } catch (e) {
                                if (!mounted) {
                                  return;
                                }
                                btnLoading = false;

                                Navigator.pop(context);

                                if (!mounted) {
                                  return;
                                }
                                DSnackBar.errorSnackBar(
                                  title: AppLocalizations.of(context)!.somethingWentWrong,
                                );
                              } finally {
                                btnLoading = false;

                                if (!mounted) return;

                                btnLoading = false;
                              }
                            }
                          },
                          tittleText: Text(AppLocalizations.of(context)!.connect)),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> pushToAdminNavigationPage(BuildContext context) async {
    print('pushToNavigation');
    int sickLeave = 0;
    int casualLeave = 0;
    int annualLeave = 0;
    int maternityLeave = 0;
    int paternityLeave = 0;
    int bereavementLeave = 0;
    int marriageLeave = 0;
    int compensatoryLeave = 0;
    int unpaidLeave = 0;
    int studyLeave = 0;
    int emergencyLeave = 0;
    int publicHoliday = 0;
    int adoptionLeave = 0;
    int parentalLeave = 0;
    int religiousLeave = 0;
    int earnedLeave = 0;
    int otherLeave = 0;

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

    final timeProvider = Provider.of<TimeProvider>(context, listen: false);
    await timeProvider.initialize();
    final adminManagementProvider = await Provider.of<AdminManagementProvider>(context, listen: false);
    final dAProvider = Provider.of<DailyAttendanceProvider>(context, listen: false);
    final eProvider = Provider.of<EmployeeProvider>(context, listen: false);
    final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
    final leaveProvider = Provider.of<LeaveApplicationProvider>(context, listen: false);
    final homeProvider = Provider.of<HomePageProvider>(context, listen: false);
    final navProvider = Provider.of<AdminNavigationProvider>(context, listen: false);
    print('pushToNavigation1');

    dAProvider.updateSelectedDate(timeProvider.currentDateTime);

    // Optional: keep only if necessary to prevent race conditions
    await eProvider.loadProfiles(fromAdminNavigation: true, macId: FaceLocalData.adminMacId);
    await Future.delayed(const Duration(milliseconds: 50));

    print('pushToNavigation2');

    await deviceProvider.loadDevices(FaceLocalData.adminMacId);
    await Future.delayed(const Duration(milliseconds: 100));

    await leaveProvider.getAllApplication(FaceLocalData.adminMacId);

    for (var leave in leaveProvider.allEmployeeApllication) {
      final category = leave.leaveCategory.toLowerCase().trim();

      if (sickKeywords.contains(category)) {
        sickLeave++;
      } else if (casualKeywords.contains(category)) {
        casualLeave++;
      } else if (annualKeywords.contains(category)) {
        annualLeave++;
      } else if (maternityKeywords.contains(category)) {
        maternityLeave++;
      } else if (paternityKeywords.contains(category)) {
        paternityLeave++;
      } else if (bereavementKeywords.contains(category)) {
        bereavementLeave++;
      } else if (marriageKeywords.contains(category)) {
        marriageLeave++;
      } else if (compensatoryKeywords.contains(category)) {
        compensatoryLeave++;
      } else if (unpaidKeywords.contains(category)) {
        unpaidLeave++;
      } else if (studyKeywords.contains(category)) {
        studyLeave++;
      } else if (emergencyKeywords.contains(category)) {
        emergencyLeave++;
      } else if (publicHolidayKeywords.contains(category)) {
        publicHoliday++;
      } else if (adoptionKeywords.contains(category)) {
        adoptionLeave++;
      } else if (parentalKeywords.contains(category)) {
        parentalLeave++;
      } else if (religiousKeywords.contains(category)) {
        religiousLeave++;
      } else if (earnKeywords.contains(category))
        earnedLeave++;
      else {
        otherLeave++;
      }
    }

    await dAProvider.fetchAttendanceByDateAndDevice(
      context,
      macId: FaceLocalData.adminMacId,
      date: formatDateToYMD(dAProvider.selectedDate!),
    );

    int lateCount = 0;

    if (dAProvider.presentList.isNotEmpty) {
      for (final employee in eProvider.profiles) {
        if (await dAProvider.checkLateOnNot(employee, context)) {
          lateCount++;
        }
      }
    }
    int totalValidEmployee = eProvider.profiles.where((e)=>isValidEmployee(e)).toList().length;

    try {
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
      print("HomeProvider Initialize Problem $e");
    }
    try {
      final taskProvider = await Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
    } catch (e) {
      print('e');
    }
    await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);

    print('pushToNavigation3');
  }

  Future<void> localSaving(DeviceModel deviceModel) async {
    FaceLocalData.adminMacId = deviceModel.macAddress!;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);

    await FaceLocalData.saveAdminData();
  }

  Future<void> resetFullData() async {
    // final currentEmployeeAtDatabase = CurrentEmployeeAttendanceDatabase();
    final allEmployeeAtDatabase = AllAttendanceDatabase();
    final currentEmployeeDatabase = CurrentEmployeeDatabase();
    final deviceDatabase = DeviceDatabase();
    final databaseHelper = faceDatabaseHelper();
    final notiDbHelper = AdminNotificationDbHelper();
    final uDatabase = UserDatabase();
    final adminAsEmployeeDatabase = AdminAsEmployeeDatabase();

    await allEmployeeAtDatabase.clearAllAttendanceTables();
    await currentEmployeeDatabase.clear();
    await deviceDatabase.clearAll();
    await notiDbHelper.clearAllNotifications();
    await uDatabase.clearUsers();
    await uDatabase.clearSyncTableAll();
    adminAsEmployeeDatabase.clearEmployeeAsAdmin();
    await FaceLocalData.resetAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await prefs.remove('active_device_mac');
  }

  Future<void> SendPasswordToConnect(BluetoothDevice device, List<int> passwordBytes,AdminManagementProvider provider) async {
    try {
      // Ensure the device is connected
      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      // Get write and read characteristics
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      List<int> currentEmail = utf8.encode(LocalData.userEmail.toLowerCase());
      // Construct the command and Store references globally
      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes, ...currentEmail, 0x0A];
      // Write to the device
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      await Future.delayed(const Duration(seconds: 1));
      // Read response
      ReadValue = await BluetoothConstants.characteristicForRead!.read();
      print('ReadValue : with passwords : ${passwordBytes} and ${ReadValue}');

      final last = ReadValue[ReadValue.length - 1];
      final secondLast = ReadValue[ReadValue.length - 2];

      if (secondLast == 0 && last == 0) {
        // ---------------------------
        // PASSWORD RIGHT → MAIN TASK
        // ---------------------------

        final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
        Navigator.pop(context);
        CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.deleting}...');

        print('password right');
        this.setState(() {
          searchingForDevice = false;
        });

        print('$searchingForDevice');

        List<AdminModel> adminModels =
        provider.admins.where((admin) => _selectedAdminIds.contains(admin.id)).toList();
        _toggleSelectionMode();

        print('comhere:-1');
        await provider.RemoveThisAdminToThisDevice(adminModels, FaceLocalData.adminMacId);
        print('comhere: 0');

        print('faceLocalData.isCurrentAdmin: ${FaceLocalData.isCurrentAdmin}');
        if (FaceLocalData.isCurrentAdmin) {
          print('comhere:0.1:');
          print('comhere:0.2: ${deviceProvider.deviceList.length}');
          print('comhere:0.3: ${deviceProvider.deviceList}');
          bool onlyCurrentOne =
          deviceProvider.deviceList.any((e) => e.macAddress == FaceLocalData.adminMacId);

          if (deviceProvider.deviceList.isEmpty ||
              (deviceProvider.deviceList.length == 1 && onlyCurrentOne)) {
            print('comehere:1');
            await Future.delayed(Duration(seconds: 2));
            print('comehere:2');
            print('comehere:3');
            return;
          } else {
            try {
              await localSaving(deviceProvider.deviceList[0]);
              deviceProvider.setActiveDeviceByMac(deviceProvider.deviceList[0].macAddress!);
              await pushToAdminNavigationPage(context);
              Navigator.pop(context);
              DSnackBar.successSnackBar(
                  title: AppLocalizations.of(context)!.deviceActivatedSuccessfully, icon: 0);
            } catch (e) {
              DSnackBar.errorSnackBar(
                  title: AppLocalizations.of(context)!.failedToActivateDevice);
            }
          }

          FaceLocalData.isCurrentAdmin = false;
        } else {
          if (!mounted) return;
          Navigator.pop(context);
          DSnackBar.successSnackBar(
              title: '${AppLocalizations.of(context)!.adminDeletedSuccessfully}.');
        }

      } else if (secondLast == 1 && last == 0) {
        // ---------------------------
        // PASSWORD NOT MATCHED
        // ---------------------------
        if (!mounted) return;
        setState(() {
          btnLoading = false;
          searchingForDevice = false;
        });
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);

      } else if (secondLast == 0 && last == 1) {
        // ---------------------------
        // EMAIL NOT AUTHORIZED
        // ---------------------------
        if (!mounted) return;
        setState(() {
          btnLoading = false;
          searchingForDevice = false;
        });
        Navigator.pop(context);
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.invalidCredentials);

      } else {
        // ---------------------------
        // SOMETHING WENT WRONG
        // ---------------------------
        if (!mounted) return;
        setState(() {
          btnLoading = false;
          searchingForDevice = false;
        });
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
      }


      // if (ReadValue.length >= 2 && ReadValue[ReadValue.length - 1] == 0 && ReadValue[ReadValue.length - 2] == 0) {
      //   final deviceProvider = Provider.of<DeviceManagementProvider>(context, listen: false);
      //   Navigator.pop(context);
      //   CustomAlertDialog().showAlertCircular('${AppLocalizations.of(context)!.deleting}...');
      //
      //   print('password right');
      //   this.setState(() {
      //     searchingForDevice = false;
      //   });
      //
      //   print('$searchingForDevice');
      //
      //   List<AdminModel> adminModels =
      //   provider.admins.where((admin) => _selectedAdminIds.contains(admin.id)).toList();
      //   _toggleSelectionMode();
      //
      //   print('comhere:-1');
      //   await provider.RemoveThisAdminToThisDevice(adminModels, FaceLocalData.adminMacId);
      //   print('comhere: 0');
      //
      //   print('faceLocalData.isCurrentAdmin: ${FaceLocalData.isCurrentAdmin}');
      //   if (FaceLocalData.isCurrentAdmin) {
      //     print('comhere:0.1:');
      //     print('comhere:0.2: ${deviceProvider.deviceList.length}');
      //     print('comhere:0.3: ${deviceProvider.deviceList}');
      //     bool onlyCurrentOne =
      //     deviceProvider.deviceList.any((e) => e.macAddress == FaceLocalData.adminMacId);
      //
      //     if (deviceProvider.deviceList.isEmpty ||
      //         (deviceProvider.deviceList.length == 1 && onlyCurrentOne)) {
      //       print('comehere:1');
      //       await Future.delayed(Duration(seconds: 2));
      //       print('comehere:2');
      //       print('comehere:3');
      //
      //       return;
      //     } else {
      //       try {
      //         await localSaving(deviceProvider.deviceList[0]);
      //         deviceProvider.setActiveDeviceByMac(deviceProvider.deviceList[0].macAddress!);
      //         await pushToAdminNavigationPage(context);
      //         Navigator.pop(context);
      //         DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.deviceActivatedSuccessfully, icon: 0);
      //       } catch (e) {
      //         DSnackBar.errorSnackBar(
      //             title: AppLocalizations.of(context)!.failedToActivateDevice);
      //       }
      //     }
      //
      //     FaceLocalData.isCurrentAdmin = false;
      //   } else {
      //     if (!mounted) {
      //       return;
      //     }
      //     Navigator.pop(context);
      //
      //     DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.adminDeletedSuccessfully}.');
      //   }
      // } else {
      //   if (!mounted) {
      //     return;
      //   }
      //   setState(() {
      //     btnLoading = false;
      //     searchingForDevice = false;
      //   });
      //   Navigator.pop(context);
      //   DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
      // }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        btnLoading = false;
        searchingForDevice = false;
      });
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);

    }
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: searchingForDevice
          ? AppBar(
        title: Text(
          'Admin List',
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        centerTitle: true,
      )
          : AppBar(
        centerTitle: !_isSelectionMode,
        leading: _isSelectionMode
            ? IconButton(
          icon: const Icon(Icons.close),
          onPressed: _toggleSelectionMode,
        )
            : null,
        title: _isSelectionMode
            ? Text(
          '${_selectedAdminIds.length} ${AppLocalizations.of(context)!.selected}',
          style: TextStyle(
            fontSize: 18.sp,
            color: Colors.black.withOpacity(0.8),
          ),
        )
            : Text(
          AppLocalizations.of(context)!.adminList,
          style: TextStyle(
            fontSize: 20.sp,
            color: Colors.black.withOpacity(0.6),
          ),
        ),
        actions: _isSelectionMode
            ? [
          Consumer<AdminManagementProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: Icon(
                  _selectedAdminIds.length == provider.admins.length ? Icons.deselect : Icons.select_all,
                ),
                tooltip: _selectedAdminIds.length == provider.admins.length ? AppLocalizations.of(context)!.deselectAll : AppLocalizations.of(context)!.selectAll,
                onPressed: () => _selectAll(provider),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: DColors.primary),
            tooltip: AppLocalizations.of(context)!.deleteSelected,
            onPressed: _selectedAdminIds.isEmpty
                ? null
                : () => _deleteSelectedAdmins(Provider.of<AdminManagementProvider>(context, listen: false)),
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
              Navigator.push(context, MaterialPageRoute(builder: (context) => AdminManagementGuidePage()));
            },
          ),
          SizedBox(width: 10,),
        ],
      ),
      body: Consumer<AdminManagementProvider>(
        builder: (BuildContext context, AdminManagementProvider provider, Widget? child) {
          if (provider.admins.isEmpty) {
            return Center(
              child: searchingForDevice
                  ? Center(
                child: CircularProgressIndicator(),
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    DIcons.no_admin,
                    height: 200.h,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    AppLocalizations.of(context)!.noAdminsFound,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  TextButton(
                    onPressed: () => _refreshAdmins(provider),
                    child:  Text('${AppLocalizations.of(context)!.tapToRefresh}'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refreshAdmins(provider),
            color: DColors.primary,
            child: searchingForDevice
                ? Center(child: CircularProgressIndicator())
                : Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              child: ListView.builder(
                itemCount: provider.admins.length,
                itemBuilder: (context, index) {
                  final admin = provider.admins[index];
                  final isSelected = _selectedAdminIds.contains(admin.id);

                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Material(
                      elevation: _isSelectionMode && isSelected ? 4 : 0,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          // border: _isSelectionMode && isSelected
                          //     ? Border.all(
                          //         color: DColors.primary, width: 2)
                          //     : null,
                          // color: _isSelectionMode && isSelected
                          //     ? DColors.primary.withOpacity(0.1)
                          //     : null,
                        ),
                        child: ListTile(
                          minTileHeight: 50.h,
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_isSelectionMode)
                                Padding(
                                  padding: EdgeInsets.only(right: 8.w),
                                  child: Checkbox(
                                    value: isSelected,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        if (value == true) {
                                          _selectedAdminIds.add(admin.id!);
                                        } else {
                                          _selectedAdminIds.remove(admin.id!);
                                        }
                                      });
                                    },
                                    activeColor: DColors.primary,
                                  ),
                                ),
                              SizedBox(
                                width: 50.w,
                                height: 50.h,
                                child: CircleAvatar(
                                  backgroundColor: Colors.grey.shade300,
                                  child: FittedBox(
                                    child: Text(
                                      admin.name!.substring(0, 1).toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 30.sp,
                                        color: DColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          title: Row(
                            children: [
                              Text(
                                admin.name!,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: DColors.fBlack,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (admin.email == LocalData.userEmail)
                                Padding(
                                  padding: EdgeInsets.only(left: 8.w),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: DColors.primary.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      AppLocalizations.of(context)!.currentUser,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: DColors.primary,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            admin.email!,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: DColors.primary,
                            ),
                          ),
                          trailing: _isSelectionMode
                              ? null
                              : Icon(
                            Icons.arrow_forward_ios,
                            size: 16.sp,
                            color: Colors.grey,
                          ),
                          onTap: () {
                            if (_isSelectionMode) {
                              setState(() {
                                if (isSelected) {
                                  _selectedAdminIds.remove(admin.id!);
                                } else {
                                  _selectedAdminIds.add(admin.id!);
                                }
                              });
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdminDetailScreen(admin: admin),
                                ),
                              );
                            }
                          },
                          onLongPress: () {
                            if (!_isSelectionMode) {
                              setState(() {
                                _isSelectionMode = true;
                                _selectedAdminIds.add(admin.id!);
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
