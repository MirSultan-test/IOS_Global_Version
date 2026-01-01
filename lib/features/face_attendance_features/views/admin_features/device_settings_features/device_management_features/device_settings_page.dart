import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:com.grozziie.printer/features/base_section/view/base_screen.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/all_attendance_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/database/device_database.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/localData/face_localdata.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/device_management_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/device_management_features/face_battery_status.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/widgets/data_transfer_guide_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/button/cancel_button.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/popup_dialog/alert_dialog.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../../bottom_nav_bar/view/bottom_nav_screen.dart';
import '../../../../../power_bank/find_device_screen.dart';
import '../../../../models/device_model.dart';
import '../../../../provider/admin_management_provider.dart';
import '../../../../provider/admin_navigation_provider.dart';
import '../../../../provider/daily_attendance_provider.dart';
import '../../../../provider/employee_provider.dart';
import '../../../../provider/home_page_provider.dart';
import '../../../../provider/leave_application_provider.dart';
import '../../../../provider/task_provider.dart';
import '../../../../provider/time_provider.dart';
import '../../../../widgets/transferProgressDialog.dart';
import 'face_command_list.dart';
import 'face_set_password.dart';
import 'face_time_and_date_set.dart';

class DeviceSettingsPage extends StatefulWidget {
  final int index;
  final bool isActive;
  final String macId;

  DeviceSettingsPage({required this.index, Key? key, required this.isActive,required this.macId})
      : super(key: key);

  @override
  State<DeviceSettingsPage> createState() => _DeviceSettingsPageState();
}

class _DeviceSettingsPageState extends State<DeviceSettingsPage> {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final List<ScanResult> _scanResults = [];
  static const int SCAN_TIMEOUT_SECONDS = 6;
  String? targetDeviceName;
  bool isRemoving = false;
  bool loading = false;
  bool isConnecting = false;
  // String? password = FaceLocalData.adminPassword;
  Timer? reconnectionTimer;
  int retryCount = 0;
  static const int maxRetries = 3;
  String deviceName = "";
  String selectedMacAddress = "";
  String selectedDeviceName = "";
  static const String DEVICE_SEARCH_KEY = "";

  bool isEmployeeDataChecked = false;
  bool isAttendanceRecordsChecked = false;
  bool isDeviceSettingsChecked = false;
  bool isFaceTemplatesChecked = false;
  List<int> ReadValue = [];
  bool deviceFound = false;
  bool alreadyTryToConnect = false;
  StreamSubscription<List<ScanResult>>? scanSubscription;
  StreamSubscription? _scanSubscription;

  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration operationTimeout = Duration(seconds: 5);
  static const Duration reconnectionDelay = Duration(seconds: 5);

  TextEditingController nameController = TextEditingController();

  // Sample device data - in a real app this would come from your device
  final List<String> icons = [
    DIcons.face_settings,
    DIcons.changePassword,
    DIcons.chartRelationshipIcon,
    DIcons.battertPercentage,
    DIcons.time_settings,
    DIcons.cloudUploadIcon,
    DIcons.copyIcon,
    DIcons.folderExportIcon,
    DIcons.device_reset
  ];

  @override
  void initState() {
    super.initState();
    SetThisDeviceMacId();
    SearchDeviceAndConnect();
    rememberPasswordSet();
    getAllEmployeeAttendanceDataFromApiAndSaveToLocal(FaceLocalData.adminMacId);
  }

  Future<void> rememberPasswordSet() async {
    final prefs = await SharedPreferences.getInstance();
    String? rememberPassword = await prefs.getString('savedPasswordFace');
    print('remember Password: $rememberPassword ${rememberPassword?.length}');
    if(FaceLocalData.deviceExists(widget.macId))
      {
        passwordController.text =  FaceLocalData.getPasswordForDevice(widget.macId)??"";
      }

  }

  Future<void> SetThisDeviceMacId() async
  {
    targetDeviceName = widget.macId;
  }

  Future<void> SearchDeviceAndConnect() async {
    print("SearchDeviceAndConnect");
    await disconnectAllBluetoothDevices();
    print("disconnectAllBluetoothDevices completed");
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
          DSnackBar.errorSnackBar(title: "Bluetooth must be enabled to scan.");
          return;
        }
      }

      // Cancel any previous scan subscription
      await _scanSubscription?.cancel();
      await Future.delayed(Duration(milliseconds: 10));

      print('startScan');
      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: SCAN_TIMEOUT_SECONDS),
      );
      print('startScan1');

      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) async {
          print('startScan2');

          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';


            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);

            print('deviceName: $deviceName, deviceId: $deviceId');
            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (deviceName
                .toUpperCase()
                .contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults
                  .any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                // print('searching Device :${deviceId.trim()}');

                _scanResults.add(result);

                if (deviceId.trim().toLowerCase() == targetDeviceName.toString().toLowerCase()) {


                  // await _onConnectPressed(result.device);
                   simpleConnect(result.device,);
                  _cleanupScan();

                  return;
                } else {
                  // print(
                  //     'else Device : ${deviceId.trim()} target: ${targetDeviceName}');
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
        },
      );

      await Future.delayed(Duration(seconds: SCAN_TIMEOUT_SECONDS));
    } catch (e) {
      debugPrint("Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.bluetoothError);
    }
  }

  Future<void> simpleConnect(BluetoothDevice currentDevice) async {
    if(currentDevice==null)
      {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.deviceNotThere);
        return;
      }
    try {
      try {
        await currentDevice.connect();
        BluetoothConstants.connectedDevice = currentDevice;
        BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(currentDevice);
        BluetoothConstants.characteristicForRead = await getReadCharacteristic(currentDevice);

      } catch (e) {
        print("before connect problem: $e");
      }

      await _compareTimeAndShowDialog();
    } catch (e) {
      print("connect Problem : $e");
    }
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

  Future<void> _compareTimeAndShowDialog() async {
    if (!BluetoothConstants.connectedDevice!.isConnected) {
      try {
        await BluetoothConstants.connectedDevice!.connect();
      } catch (e) {
        print('connectProblem: $e');
      }
    }

    // Replace with your Bluetooth read time command
    List<int> readTimeCommand = [
      0x1B,
      0x0A,
      0x02,
      0x0C,
      0x41,
      0x48,
      0x4D,
      0x53,
      0x46
    ];
    await BluetoothConstants.characteristicForWrite!.write(readTimeCommand);
    List<int> timeValue =
    await BluetoothConstants.characteristicForRead!.read();

    // Parse machine time (assuming received values are [hour, minute, second])
    int machineHour = convertGetValueToint(timeValue[5]);
    int machineMinute = convertGetValueToint(timeValue[6]);
    int machineSecond =
    convertGetValueToint(timeValue[7]);

    DateTime machineDateTime = DateTime.now().copyWith(
      hour: machineHour,
      minute: machineMinute,
      second: machineSecond,
    );


    DateTime systemDateTime = DateTime.now();

    int differenceInSeconds =
    machineDateTime.difference(systemDateTime).inSeconds.abs();

    if (differenceInSeconds > 10) {
      if (!context.mounted) {
        return;
      }
      Future.delayed(Duration.zero, () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.timeMismatch),
              content: Text(AppLocalizations.of(context)!
                  .doYouWantToAdjustYourMachineTime),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.no),
                ),
                TextButton(
                  onPressed: () async {
                    await _setCurrentSystemTime();
                    if (Navigator.canPop(context)) Navigator.pop(context);
                    if (Navigator.canPop(context)) Navigator.pop(context);
                    disconnectAllBluetoothDevices();
                  },
                  child: Text(AppLocalizations.of(context)!.yes),
                ),
              ],
            );
          },
        );
      });
    }
    else
      {
        disconnectAllBluetoothDevices();
      }


  }

  Future<void> _setCurrentSystemTime() async {
    TimeOfDay now = TimeOfDay.now();
    List<int> timeCommand = [
      0x1B, 0x0A, 0x02, 0x0C, 0x53,
      convertIntToHexStringInt(now.hour), convertIntToHexStringInt(now.minute),
      convertIntToHexStringInt(DateTime.now().second),
      0x02
    ];
    await BluetoothConstants.characteristicForWrite!.write(timeCommand);
    DSnackBar.successSnackBar(
        title: AppLocalizations.of(context)!.setSuccessfully);

  }

  Future<void> getAllEmployeeAttendanceDataFromApiAndSaveToLocal(
      String macId) async {
    final dailyAttendanceProvider =
    Provider.of<DailyAttendanceProvider>(context, listen: false);
    try {
      await dailyAttendanceProvider.getAllAttendanceDataFromApi(macId: macId);
    } catch (e) {
      print('Error fetching attendance data: $e');
    }
  }

  Future<void> disconnectAllBluetoothDevices() async {
    // print("disconnecting all devices...");
    try {
      // Get all currently connected devices
      List<BluetoothDevice> connectedDevices =
      await FlutterBluePlus.connectedDevices;

      if (connectedDevices.isEmpty) {
        print("No connected devices found.");
        return;
      }

      for (BluetoothDevice device in connectedDevices) {
        try {
          BluetoothConnectionState connectionState =
          await device.connectionState.first;

          if (connectionState == BluetoothConnectionState.connected) {
            print(
                "Disconnecting from: ${device.platformName} (${device.remoteId})");
            await device.disconnect();
            print("Disconnected from: ${device.platformName}");
          } else {
            print("${device.platformName} is already disconnected.");
          }
        } catch (deviceError) {
          print(
              "Error disconnecting from ${device.platformName}: $deviceError");
        }
      }
    } catch (e) {
      print("Error while disconnecting devices: $e");
    }
  }

  Future<void> clickOnName() async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }
    print('start1');
    await startDeviceSearch();

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
    print('end1');
  }

  Future<void> startDeviceSearch() async {
    if (isConnecting || !mounted) return;

    try {
      isConnecting = true;

      final prefs = await SharedPreferences.getInstance();
      final savedDeviceId = prefs.getString('connectedDeviceIdFace');
      // password = prefs.getString('savedPasswordFace');

      if (savedDeviceId == null) {
        throw Exception('No saved device ID found');
      }

      if (BluetoothConstants.connectedDevice != null &&
          BluetoothConstants.isConnected) {
        _showNameChangeDialog(context);
        isConnecting = false;
        return;
      }
      print('before disconneting Device');

      await _disconnectExistingDevice();
      await _startScanningForDevice(savedDeviceId);
    } catch (e) {
      if (mounted) {
        isConnecting = false;
        reconnectWithDelay();
      }
    }
  }

  void reconnectWithDelay() {
    reconnectionTimer?.cancel();
    reconnectionTimer = Timer(reconnectionDelay, () {
      if (mounted && !isConnecting) {
        startDeviceSearch();
      }
    });
  }

  Future<void> _startScanningForDevice(String savedDeviceId) async {
    print('startScanning device');
    await FlutterBluePlus.stopScan();
    scanSubscription?.cancel();

    await FlutterBluePlus.startScan(timeout: connectionTimeout);

    scanSubscription = FlutterBluePlus.scanResults.listen(
          (results) async {
        for (ScanResult result in results) {
          if (result.device.remoteId.toString() == savedDeviceId) {
            print('matched');
            await FlutterBluePlus.stopScan();
            scanSubscription?.cancel();
            if (mounted) {
              await connectToDevice(result.device);
            }
            return;
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => isConnecting = false);
          reconnectWithDelay();
        }
      },
      onDone: () {
        if (mounted) {
          setState(() => isConnecting = false);
        }
      },
    );
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    if (!mounted) return;
    print('connectiontodevice1');

    try {
      await device
          .connect(timeout: connectionTimeout)
          .timeout(connectionTimeout);

      BluetoothConstants.connectedDevice = device;
      print('connectiontodevice2');

      final characteristics = await Future.wait([
        getWriteCharacteristic(device).timeout(operationTimeout),
        getReadCharacteristic(device).timeout(operationTimeout),
      ]);

      BluetoothConstants.characteristicForWrite = characteristics[0];
      BluetoothConstants.characteristicForRead = characteristics[1];

      if (mounted) {
        _showNameChangeDialog(context);
      }
    } catch (e) {
      if (retryCount < maxRetries && mounted) {
        retryCount++;
        setState(() {});
        await Future.delayed(const Duration(seconds: 1));
        await connectToDevice(device);
      } else {
        retryCount = 0;
        BluetoothConstants.connectedDevice = null;
        if (mounted) {
          setState(() {
            isConnecting = false;
          });
          startDeviceSearch();
        }
      }
    }
  }

  void _showNameChangeDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            AppLocalizations.of(context)!.changeDeviceName,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  helperText:
                  AppLocalizations.of(context)!.enter2To14Characters,
                  errorText: (nameController.text.length < 2 ||
                      nameController.text.length > 14)
                      ? AppLocalizations.of(context)!
                      .nameMustBe2To14CharactersLong
                      : null,
                ),
                maxLength: 14,
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Flexible(
                    child: CancelButton(
                        height: 44,
                        tittle: AppLocalizations.of(context)!.cancel)),
                const SizedBox(width: 16),
                Flexible(
                  child: PrimaryButton(
                      height: 44,
                      onPressed: () async {
                        try {
                          List<int> nameBytes =
                              nameController.text.trim().codeUnits;
                          if (nameController.text.isEmpty) {
                            DSnackBar.errorSnackBar(
                                title: AppLocalizations.of(context)!
                                    .nameMustBe2To14CharactersLong);
                            return;
                          }
                          deviceName = nameController.text;
                          SharedPreferences localStorage =
                          await SharedPreferences.getInstance();
                          localStorage.setString(
                              "PowerBankName", nameController.text);

                          List<int> askCommandBytes = [
                            0x1B,
                            0x0B,
                            0x7F,
                            ...nameBytes,
                            0x0A,
                          ];

                          var characteristic = await getWriteCharacteristic(
                              BluetoothConstants.connectedDevice!);
                          await characteristic.write(askCommandBytes);

                          running = false;

                          //await BluetoothConstants.connectedDevice!.disconnect();
                          await Future.delayed(const Duration(seconds: 2));

                          await FlutterBluePlus.startScan(
                            timeout: const Duration(seconds: 4),
                            androidUsesFineLocation: false,
                          );

                          var subscription = FlutterBluePlus.scanResults
                              .listen((results) async {
                            for (ScanResult r in results) {
                              if (r.device.remoteId ==
                                  BluetoothConstants
                                      .connectedDevice!.remoteId) {
                                await FlutterBluePlus.stopScan();
                                await r.device.connect();
                                BluetoothConstants.connectedDevice = r.device;
                                break;
                              }
                            }
                          });

                          // Clean up subscription after scan timeout
                          await Future.delayed(const Duration(seconds: 1));
                          subscription.cancel();

                          DSnackBar.successSnackBar(
                              title: AppLocalizations.of(context)!
                                  .setSuccessfully);
                          Navigator.of(context).pop();
                        } catch (e) {
                          //Toaster.error('Error: ${e.toString()}');
                          DSnackBar.successSnackBar(
                              title: AppLocalizations.of(context)!
                                  .setSuccessfully);
                          Navigator.of(context).pop();
                        }
                      },
                      tittleText: Text(AppLocalizations.of(context)!.set)),
                )
              ],
            )
          ],
        );
      },
    );
  }

  Future<void> _disconnectExistingDevice() async {
    try {
      await BluetoothConstants.connectedDevice
          ?.disconnect()
          .timeout(const Duration(seconds: 2));
    } catch (e) {}
  }

  Future<void> RemoveDevice() async {
    setState(() {
      isRemoving = true;
    });

    final provider =
    Provider.of<DeviceManagementProvider>(context, listen: false);

    try {
      if (widget.isActive) {
        String? nextMacId = await provider.switchToAnotherDevice(
            provider.deviceList[widget.index].macAddress!);

        if (nextMacId == null) {
          // Fully delete and go to base screen
          await fullyDeleteAndGoToBase(provider);
          return;
        }

        await localSaving(nextMacId);

        // Disconnect websocket and reconnect

        final adminNotificaitonProvider =
        Provider.of<AdminNavigationProvider>(context, listen: false);
        adminNotificaitonProvider.disconnectNotificationSocket();
        await Future.delayed(Duration(seconds: 1));

        Navigator.pop(context);

        provider
            .removeDeviceByMac(provider.deviceList[widget.index].macAddress!);

        if(!mounted) {
          return;
        }
        await pushToAdminNavigationPage(context);
        return;
      } else {
        Navigator.pop(context);
        await provider
            .removeDeviceByMac(provider.deviceList[widget.index].macAddress!);
        if(!mounted)
        {
          return;
        }
        await pushToAdminNavigationPage(context);
        return;
      }
    } finally {
      // Always reset the flag, even if return is hit

      isRemoving = false;
    }
  }

  Future<void> fullyDeleteAndGoToBase(DeviceManagementProvider provider) async {
    final adminNotificaitonProvider =
    Provider.of<AdminNavigationProvider>(context, listen: false);
    BluetoothConstants.isConnected = false;

    CustomAlertDialog().showAlertCircular("${AppLocalizations.of(context)!.deleting}...");

    // Provider.of<AdminNavigationProvider>(context, listen: false).setIndex(0);

    await provider.removeDeviceByMac(FaceLocalData.adminMacId);
    await Future.delayed(const Duration(seconds: 2));
    // return;
    await FaceLocalData.resetAll();
     adminNotificaitonProvider.disconnectNotificationSocket();
    if (!context.mounted) return; // ← prevents crash

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => BottomNavBarScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Future<void> localSaving(String macID) async {
    FaceLocalData.adminMacId = macID;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('firstTime', false);
    await FaceLocalData.saveAdminData();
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
    final adminManagementProvider =
    await Provider.of<AdminManagementProvider>(context, listen: false);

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
    print('pushToNavigation1');

    dAProvider.updateSelectedDate(timeProvider.currentDateTime);

    // Optional: keep only if necessary to prevent race conditions
    await eProvider.loadProfiles(fromAdminNavigation: true,macId: FaceLocalData.adminMacId);
    await Future.delayed(const Duration(milliseconds: 50));

    print('pushToNavigation2');

    await deviceProvider.loadDevices(FaceLocalData.adminMacId);
    await Future.delayed(const Duration(milliseconds: 100));

    await leaveProvider.getAllApplication(FaceLocalData.adminMacId);

    for (var leave in leaveProvider.allEmployeeApllication) {
      final category = leave.leaveCategory.toLowerCase().trim();

      if (sickKeywords.contains(category)) {
        sickLeave++;
      } else if(earnKeywords.contains(category)) earnedLeave++;
      else if (casualKeywords.contains(category)) {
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
      } else {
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
        if (await dAProvider.checkLateOnNot(employee,context)) {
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
      final taskProvider =
      await Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchAllTasksFromServer(FaceLocalData.adminMacId);
    } catch (e) {
      print('e');
    }
    await adminManagementProvider.LoadAdmins(FaceLocalData.adminMacId);
    print('pushToNavigation3');
  }

  String formatDateToYMD(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    scanSubscription?.cancel();
    reconnectionTimer?.cancel();
    super.dispose();
  }

// TM-E25800(BLE)
  @override
  Widget build(BuildContext context) {
    int employeeCount =
        Provider.of<EmployeeProvider>(context, listen: false).profiles.length;
    return Consumer<DeviceManagementProvider>(
      builder: (BuildContext context, DeviceManagementProvider provider,
          Widget? child) {
        // SAFETY CHECK
        if (provider.deviceList.isEmpty ||
            widget.index >= provider.deviceList.length) {
          return Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context)!.deviceSetting)),
            body:
            Center(child: Text("${AppLocalizations.of(context)!.deviceNotThere}.")),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.deviceSetting,
              style: TextStyle(
                  fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
            centerTitle: true,
          ),
          body: loading
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Device Image (takes 1/3 of screen height)
                Container(
                  height: MediaQuery.of(context).size.height / 3,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      DIcons.face_at_machine,
                      height: MediaQuery.of(context).size.height / 3.5,
                    ),
                  ),
                ),

                // Title
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    AppLocalizations.of(context)!.deviceDetails,
                    style: TextStyle(
                      color: DColors.primary,
                      fontSize: 14.sp,
                    ),
                  ),
                ),

                Divider(
                  height: 1.h,
                  color: DColors.primary.withOpacity(0.1),
                ),

                // Device Details List
                InkWell(
                  onTap: () async {
                    await clickOnName();
                  },
                  child: _buildDetailItem(
                      context,
                      AppLocalizations.of(context)!.deviceName,
                      provider.deviceList[widget.index].deviceName ??
                          AppLocalizations.of(context)!.notAvailableYet),
                ),
                InkWell(
                  onTap: () async {
                    String? aName = provider.deviceList[widget.index].firmwareVersion!=null?provider.deviceList[widget.index].firmwareVersion:"";
                    showSetNameDialog(context,aName??"",provider);

                  },
                  child: _buildDetailItem(
                      context,
                      AppLocalizations.of(context)!.additionalName,
                      provider.deviceList[widget.index].firmwareVersion ??
                          AppLocalizations.of(context)!.notSet),
                ),
                _buildDetailItem(
                    context,
                    AppLocalizations.of(context)!.macAddress,
                    Dotted(provider.deviceList[widget.index].macAddress!.toUpperCase())),
                // _buildDetailItem(
                //     context,
                //     'Last Battery Percentage %',
                //     provider.deviceList[widget.index].battery_percentage
                //         .toString()),

                // _buildDetailItem(
                //     context,
                //     'Last Time',
                //     provider.deviceList[widget.index].lastSynced ??
                //         "00:00"),

                // _buildDetailItem(
                //     context,
                //     'Storage Available',
                //     provider.deviceList[widget.index].storageAvailable ??
                //         "not available"),
                _buildDetailItem(context, AppLocalizations.of(context)!.registeredEmployees,
                    employeeCount.toString()),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    AppLocalizations.of(context)!.deviceSettings,
                    style: TextStyle(
                      color: DColors.primary,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                Divider(
                  thickness: 1,
                  color: DColors.primary.withOpacity(0.2),
                ),
                // Additional settings
            // TextButton.icon(
            //   onPressed: () async {
            //     await searchDeviceAndConnectForSettings();
            //   },
            //   icon: Icon(Icons.settings, color: DColors.primary),
            //   label: Text(
            //     'Device Settings',
            //     style: TextStyle(
            //       color: DColors.primary,
            //       fontSize: 14.sp,
            //       decoration: TextDecoration.underline,
            //     ),
            //   ),
            // ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: DColors.primary.withOpacity(0.1),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: DColors.primary.withOpacity(0.2),
                  //     spreadRadius: 3,
                  //     blurRadius: 10,
                  //     offset: Offset(0, 6),
                  //   ),
                  //
                  // ],
                  border: Border.all(color: DColors.primary.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  title: Text(AppLocalizations.of(context)!.changeDeviceSettings,style: TextStyle(fontSize: 14.sp,color: DColors.fBlack),),
                  subtitle: Text('${AppLocalizations.of(context)!.setYourPasswordAdjustTime}.',style: TextStyle(fontSize: 12.sp,color: DColors.fBlack.withOpacity(0.5)),),
                  onTap:  () async {
                    await searchDeviceAndConnectForSettings();
                  },
                )
              ),
            ),


            // _buildSettingItem(
                //     context,
                //     'Recognition Mode',
                //     'Face + Fingerprint',
                //     icons[0],
                //     () => _showSettingOptions(
                //             context, 'Recognition Mode', [
                //           'Face Only',
                //           'Fingerprint Only',
                //           'Face + Fingerprint',
                //           'Card Only'
                //         ])),


                // _buildSettingItem(context, 'Factory Reset',
                //     'Erase All Data', icons[1], () async {
                //       await Navigator.push(
                //           context,
                //           MaterialPageRoute(
                //               builder: (context) => FaceSetPassword()));
                //       disconnectAllBluetoothDevices();
                //     }),
                // _buildSettingItem(
                //     context,
                //     'Data Backup',
                //     'Download data',
                //     icons[5],
                //     () => Navigator.push(
                //         context,
                //         MaterialPageRoute(
                //             builder: (context) =>
                //                 DummyPage('Data Backup')))),

                // Data Transfer Section
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    AppLocalizations.of(context)!.dataTransfer,
                    style: TextStyle(
                      color: DColors.primary,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                Divider(
                  thickness: 1,
                  color: DColors.primary.withOpacity(0.2),
                ),

                _buildSettingItem(
                    context,
                    '${AppLocalizations.of(context)!.copyDataToAnotherDevice}',
                    AppLocalizations.of(context)!.transferDataWhileKeepingOriginal,
                    icons[6], () {
                  if (!widget.isActive) {
                    DSnackBar.errorSnackBar(
                        title:
                        AppLocalizations.of(context)!.thisIsNotActiveDevice);
                    return;
                  }

                  _showDataTransferDialog(context, '${AppLocalizations.of(context)!.copyData}', provider);
                }),

                // _buildSettingItem(
                //     context,
                //     'Move Data to Another Device',
                //     'Transfer data and delete from this device',
                //     icons[7], () {
                //   if (!widget.isActive) {
                //     DSnackBar.errorSnackBar(
                //         title:
                //             "This is not active device.Please Active First");
                //     return;
                //   }
                //   _showDataTransferDialog(context, 'Move Data', provider);
                // }),

                SizedBox(height: 32),

                // Device description
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Reject Button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            (isRemoving) ? null : RemoveDevice();
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide(
                                color: DColors.primary, width: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            AppLocalizations.of(context)!.removeDevice,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: DColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 18.w),
                      // Approve Button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // Handle approve action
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
                            AppLocalizations.of(context)!.save,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.sp),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: DColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(BuildContext context, String title, String subtitle,
      String asset, VoidCallback onTap) {
    return ListTile(
      leading: SvgPicture.asset(
        asset,
        color: DColors.primary,
        height: 25.h,
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 14.sp, color: DColors.primary),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12.sp, color: Colors.grey),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showSettingOptions(
      BuildContext context, String title, List<String> options) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Divider(),
              ...options.map((option) => ListTile(
                title: Text(option),
                onTap: () {
                  // Logic to handle option selection
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }

  void _showDataTransferDialog(
      BuildContext context,
      String operation,
      DeviceManagementProvider provider,
      ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // Dialog-local state (seeded from your existing fields if you need)
        String? localSelectedMac = (selectedMacAddress.isNotEmpty)
            ? selectedMacAddress
            : null;
        String? localSelectedName = (selectedDeviceName?.isNotEmpty ?? false)
            ? selectedDeviceName
            : null;

        bool localEmp = isEmployeeDataChecked;
        bool localAtt = isAttendanceRecordsChecked;
        bool localDev = isDeviceSettingsChecked;
        bool localFace = isFaceTemplatesChecked; // if you plan to use it

        return StatefulBuilder(
          builder: (context, dState) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    '$operation ${AppLocalizations.of(context)!.toAnotherDevice}',
                    style: TextStyle(fontSize: 14.sp, color: DColors.fBlack),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.help_outline,
                      color: Colors.black,
                      size: 20.h,
                    ),
                    onPressed: () async {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>DataTransferGuidePage()));
                    },
                  ),

                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${AppLocalizations.of(context)!.selectDestinationDevice}:',
                      style: TextStyle(fontSize: 12.sp)),
                  const SizedBox(height: 16),

                  // Pass dState + local selection down
                  _buildDeviceSelection(
                    context: context,
                    provider: provider,
                    selectedMac: localSelectedMac,
                    onChanged: (mac, name) {
                      dState(() {
                        localSelectedMac = mac;
                        localSelectedName = name;
                      });
                    },
                  ),

                  const SizedBox(height: 16),
                  Text('${AppLocalizations.of(context)!.selectDataToTransfer}:',
                      style: TextStyle(fontSize: 12.sp)),

                  CheckboxListTile(
                    title: Text(AppLocalizations.of(context)!.employeeData,
                        style:
                        TextStyle(fontSize: 12.sp, color: DColors.fBlack)),
                    value: localEmp,
                    onChanged: (v) => dState(() => localEmp = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text(AppLocalizations.of(context)!.attendanceRecords,
                        style:
                        TextStyle(fontSize: 12.sp, color: DColors.fBlack)),
                    value: localAtt,
                    onChanged: (v) => dState(() => localAtt = v ?? false),
                  ),
                  CheckboxListTile(
                    title: Text(AppLocalizations.of(context)!.deviceSetting,
                        style:
                        TextStyle(fontSize: 12.sp, color: DColors.fBlack)),
                    value: localDev,
                    onChanged: (v) => dState(() => localDev = v ?? false),
                  ),

                  // If you need Face Templates, uncomment and keep names consistent
                  // CheckboxListTile(
                  //   title: Text('Face Recognition Templates',
                  //       style: TextStyle(fontSize: 12.sp, color: DColors.fBlack)),
                  //   value: localFace,
                  //   onChanged: (v) => dState(() => localFace = v ?? false),
                  // ),
                ],
              ),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.cancel,
                          style: TextStyle(
                            color: DColors.primary,
                            fontSize:
                            Theme.of(context).textTheme.labelLarge?.fontSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Persist dialog-local values back to your fields
                          selectedMacAddress = localSelectedMac ?? '';
                          selectedDeviceName = localSelectedName ?? '';
                          isEmployeeDataChecked = localEmp;
                          isAttendanceRecordsChecked = localAtt;
                          isDeviceSettingsChecked = localDev;
                          isFaceTemplatesChecked = localFace;

                          print('selectedMacAddress : $selectedMacAddress');

                          if (selectedMacAddress.isEmpty) {
                            DSnackBar.errorSnackBar(
                                title: "${AppLocalizations.of(context)!.pleaseSelectDevices}.");
                            return;
                          }
                          if (!isEmployeeDataChecked &&
                              !isAttendanceRecordsChecked &&
                              !isDeviceSettingsChecked &&
                              !isFaceTemplatesChecked) {
                            DSnackBar.errorSnackBar(
                                title:
                                "${AppLocalizations.of(context)!.pleaseSelectAtLeastOneDataType}.");
                            return;
                          }

                          _showTransferProgress(context, operation);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          disabledBackgroundColor:
                          DColors.primary.withOpacity(0.7),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.send,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize:
                            Theme.of(context).textTheme.labelLarge?.fontSize,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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

// Make this a pure widget that does NOT reset values.
// It takes current selection + a callback and uses dState from parent caller.
  Widget _buildDeviceSelection({
    required BuildContext context,
    required DeviceManagementProvider provider,
    required String? selectedMac,
    required void Function(String mac, String name) onChanged,
  }) {
    final List<DeviceModel> deviceModels = provider.deviceList
        .where((d) => d.macAddress != FaceLocalData.adminMacId)
        .toList();

    if (deviceModels.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: DropdownButton<String>(
          value: null,
          isExpanded: true,
          underline: Container(),
          items:  [
            DropdownMenuItem<String>(
              value: null,
              child: Text(
                '${AppLocalizations.of(context)!.noDevicesAvailable}',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  // use your 12.sp if you have ScreenUtil available here
                ),
              ),
            ),
          ],
          onChanged: null,
        ),
      );
    }

    // If nothing selected yet, default to the first — but do NOT assign global state here.
    final String currentMac =
        selectedMac ?? deviceModels.first.macAddress!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4),
      ),
      child: DropdownButton<String>(
        value: currentMac,
        isExpanded: true,
        underline: Container(),
        items: deviceModels.map((device) {
          return DropdownMenuItem<String>(
            value: device.macAddress,
            child: Text(
              device.deviceName ?? device.macAddress ?? '',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal),
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value == null) return;
          final dev = deviceModels.firstWhere(
                (d) => d.macAddress == value,
            orElse: () => deviceModels.first,
          );
          onChanged(value, dev.deviceName ?? '');
          print('selectedMacAddress: $value');
        },
      ),
    );
  }

  Future<void> showSetNameDialog(BuildContext context, String aName, DeviceManagementProvider dProvider) async {
    TextEditingController nameController = TextEditingController();
    nameController.text = aName;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.setAdditionalName),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              TextField(
                autofocus: true,
                controller: nameController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.additionalName,
                  prefixIcon: Icon(Icons.add, color: DColors.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: DColors.primary.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: DColors.primary),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                String additionalName = nameController.text.trim();
                if (additionalName.isNotEmpty) {
                  // Handle saving the name or any other logic
                  print("Additional Name: $additionalName");
                  final deviceDatabase = DeviceDatabase();
                  await deviceDatabase.updateFirmwareVersion(dProvider.deviceList[widget.index].macAddress!, additionalName);
                  await dProvider.loadDevices(FaceLocalData.adminMacId);
                  Navigator.of(context).pop();

                  // Close the dialog after saving
                } else {
                  DSnackBar.informationSnackBar(title: "${AppLocalizations.of(context)!.pleaseEnterAName}");
                }
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        );
      },
    );
  }


  // void _showDataTransferDialog(BuildContext context, String operation,
  //     DeviceManagementProvider provider) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return StatefulBuilder(
  //         builder: (context, dState) {
  //           return AlertDialog(
  //             title: Text(
  //               '$operation to Another Device',
  //               style: TextStyle(fontSize: 14.sp, color: DColors.fBlack),
  //             ),
  //             content: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   'Select a destination device:',
  //                   style: TextStyle(fontSize: 12.sp),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 _buildDeviceSelection(context, provider),
  //                 const SizedBox(height: 16),
  //                 Text(
  //                   'Select data to transfer:',
  //                   style: TextStyle(fontSize: 12.sp),
  //                 ),
  //                 CheckboxListTile(
  //                   title: Text(
  //                     'Employee Data',
  //                     style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
  //                   ),
  //                   value: isEmployeeDataChecked,
  //                   onChanged: (bool? value) {
  //                     dState(() {
  //                       isEmployeeDataChecked = value ?? false;
  //                     });
  //                   },
  //                 ),
  //                 CheckboxListTile(
  //                   title: Text(
  //                     'Attendance Records',
  //                     style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
  //                   ),
  //                   value: isAttendanceRecordsChecked,
  //                   onChanged: (bool? value) {
  //                     setState(() {
  //                       isAttendanceRecordsChecked = value ?? false;
  //                     });
  //                   },
  //                 ),
  //                 CheckboxListTile(
  //                   title: Text(
  //                     'Device Settings',
  //                     style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
  //                   ),
  //                   value: isDeviceSettingsChecked,
  //                   onChanged: (bool? value) {
  //                     setState(() {
  //                       isDeviceSettingsChecked = value ?? false;
  //                     });
  //                   },
  //                 ),
  //                 // CheckboxListTile(
  //                 //   title: Text(
  //                 //     'Face Recognition Templates',
  //                 //     style: TextStyle(fontSize: 12.sp, color: DColors.fBlack),
  //                 //   ),
  //                 //   value: isFaceTemplatesChecked,
  //                 //   onChanged: (bool? value) {
  //                 //     setState(() {
  //                 //       isF aceTemplatesChecked = value ?? false;
  //                 //     });
  //                 //   },
  //                 // ),
  //               ],
  //             ),
  //             actions: [
  //               Row(
  //                 children: [
  //                   Expanded(
  //                     child: ElevatedButton(
  //                       onPressed: () {
  //                         Navigator.pop(context);
  //                       },
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.white,
  //                         foregroundColor: DColors.primary,
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(5),
  //                         ),
  //                         disabledBackgroundColor: Colors.grey.shade300,
  //                       ),
  //                       child: Text(
  //                         'Cancel',
  //                         style: TextStyle(
  //                           color: DColors.primary,
  //                           fontSize: Theme.of(context)
  //                               .textTheme
  //                               .labelLarge
  //                               ?.fontSize,
  //                           fontWeight: FontWeight.w500,
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                   SizedBox(width: 12),
  //                   Expanded(
  //                     child: ElevatedButton(
  //                       onPressed: () async {
  //                         print('selectedMacAddress : $selectedMacAddress');
  //                         if (selectedMacAddress.isEmpty) {
  //                           DSnackBar.errorSnackBar(
  //                               title: "Please select a device.");
  //                           return;
  //                         }
  //                         if (!isEmployeeDataChecked &&
  //                             !isAttendanceRecordsChecked &&
  //                             !isDeviceSettingsChecked &&
  //                             !isFaceTemplatesChecked) {
  //                           DSnackBar.errorSnackBar(
  //                               title: "Please select at least one data type.");
  //                           return;
  //                         }
  //
  //                         _showTransferProgress(context, operation);
  //                       },
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: DColors.primary,
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadius.circular(8),
  //                         ),
  //                         disabledBackgroundColor:
  //                             DColors.primary.withOpacity(0.7),
  //                       ),
  //                       child: Text(
  //                         "Send",
  //                         textAlign: TextAlign.center,
  //                         style: TextStyle(
  //                           color: Colors.white,
  //                           fontSize: Theme.of(context)
  //                               .textTheme
  //                               .labelLarge
  //                               ?.fontSize,
  //                         ),
  //                         maxLines: 2,
  //                         overflow: TextOverflow.ellipsis,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
  //
  // Widget _buildDeviceSelection(
  //     BuildContext context, DeviceManagementProvider provider) {
  //   final List<DeviceModel> deviceModels = provider.deviceList
  //       .where((device) => device.macAddress != FaceLocalData.adminMacId)
  //       .toList();
  //
  //   // If no devices available, show a disabled dropdown with a message
  //   if (deviceModels.isEmpty) {
  //     return Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: Colors.grey),
  //         borderRadius: BorderRadius.circular(4),
  //       ),
  //       child: DropdownButton<String>(
  //         value: null,
  //         isExpanded: true,
  //         underline: Container(),
  //         items: [
  //           DropdownMenuItem<String>(
  //             value: null,
  //             child: Text(
  //               'No devices available',
  //               style: TextStyle(
  //                   fontWeight: FontWeight.w400,
  //                   fontSize: 12.sp,
  //                   color: Colors.grey),
  //             ),
  //           ),
  //         ],
  //         onChanged: null,
  //       ),
  //     );
  //   }
  //
  //   selectedMacAddress = deviceModels[0].macAddress!;
  //   selectedDeviceName = deviceModels[0].deviceName!;
  //
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 12),
  //     decoration: BoxDecoration(
  //       border: Border.all(color: Colors.grey),
  //       borderRadius: BorderRadius.circular(4),
  //     ),
  //     child: DropdownButton<String>(
  //       value: selectedMacAddress,
  //       isExpanded: true,
  //       underline: Container(),
  //       items: deviceModels.map((device) {
  //         return DropdownMenuItem<String>(
  //           value: device.macAddress,
  //           child: Text(device.deviceName!,
  //               style:
  //                   TextStyle(fontSize: 12.sp, fontWeight: FontWeight.normal)),
  //         );
  //       }).toList(),
  //       onChanged: (value) {
  //         if (value == null) {
  //           return;
  //         }
  //         setState(() {
  //           selectedMacAddress = value!;
  //         });
  //
  //         print('selectedMacAddress: $selectedMacAddress');
  //         selectedDeviceName = deviceName;
  //       },
  //     ),
  //   );
  // }

  void _showTransferProgress(BuildContext context, String operation) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return TransferProgressDialog(
          operation: operation,
          selectedDeviceName : selectedDeviceName,
          selectedMacAddress: selectedMacAddress,
          isEmployeeDataChecked: isEmployeeDataChecked,
          isAttendanceRecordsChecked: isAttendanceRecordsChecked,
          isDeviceSettingsChecked: isDeviceSettingsChecked,
        );
      },
    );
  }

  String Dotted(String? macAddress) {
    return macAddress!.replaceAll("_", ":");
  }



  Future<void> resetDevice({required String macId}) async{
    await searchDeviceAndConnect(macId: macId);
  }

  Future<void> searchDeviceAndConnect({required String macId}) async {
    final List<ScanResult> _scanResults = [];
     const int SCAN_TIMEOUT_SECONDS = 6;
      String DEVICE_SEARCH_KEY = "";

    _scanResults.clear();
    try {
      // 🔌 Check Bluetooth state first
      BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;

      while (state != BluetoothAdapterState.on) {
        // Request user to enable Bluetooth
        await FlutterBluePlus.turnOn();

        await Future.delayed(Duration(seconds: 2));
        state = await FlutterBluePlus.adapterState.first;

        if (state != BluetoothAdapterState.on) {
          DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.bluetoothMustBeEnabled}.");
          return;
        }
      }



      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: SCAN_TIMEOUT_SECONDS),
      );

       FlutterBluePlus.scanResults.listen(
            (results) async {
          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';

              deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);


            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (deviceName
                .toUpperCase()
                .contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults
                  .any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                _scanResults.add(result);

                if (deviceId.trim() == macId) {
                  print('found Device :${deviceId.trim()}');
                  deviceFound = true;
                  await _connectAndResetDevice(result.device);
                  return;
                } else {

                }
              }
            }
          }

          if (mounted) setState(() {});
        },
        onError: (error) async {
        },
        onDone: () {
          debugPrint("Scan completed");
        },
      );
      await Future.delayed(Duration(seconds: SCAN_TIMEOUT_SECONDS));

    } catch (e) {
      debugPrint("Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
    }
  }

  String getMacAddressFromManufacturerData(Map<int, List<int>> manuData) {
    if (manuData.isEmpty) {
      return "null";
    }

    final key = manuData.keys.first;
    final bytes = manuData[key];

    //print('key: $key and bytes : $bytes');
    if (bytes == null || bytes.length < 4) {  // Minimum 6 bytes for MAC
      return "null";
    }

    // Convert to continuous hex string (little-endian company ID)
    final companyId = key.toRadixString(16).padLeft(4, '0');
    final hexBytes = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    // Reconstruct full data (7d8f638468a4 format)
    final fullHex = '${companyId.substring(2)}${companyId.substring(0, 2)}$hexBytes';
    // print("fullHex :$fullHex");
    // Format as MAC address (take from index 2, then every 2 chars with _)
    if (fullHex.length < 12) {  // Need at least 6 bytes (12 hex chars)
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

  Future<void>_connectAndResetDevice(BluetoothDevice device) async{
    try{
      await device.connect(timeout: Duration(seconds: 2));
      BluetoothConstants.characteristicForWrite =
      await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead =
      await getReadCharacteristic(device);

      String email = LocalData.userEmail;
      print('Device setting hit email:$email ');

      List<int> emailBytes = utf8.encode(email);

      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x04, 0x53,
        0,0,0,0,0,0,
        ...emailBytes,
        0x0B
      ];

      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      await Future.delayed(const Duration(seconds: 1));
      ReadValue = await BluetoothConstants.characteristicForRead!.read();
      print('Device setting input: commandBytes : $commandBytes');
      print('Device setting commandBytes : $ReadValue');

    }
    catch(e)
    {
       print('connect Problem');
    }
    device.disconnect();
    deviceFound = false;
  }

  Future<void> searchDeviceAndConnectForSettings() async {
    if(alreadyTryToConnect)
      {
        return;
      }
    CustomAlertDialog()
        .showAlertCircular(AppLocalizations.of(context)!.connecting,barrierDismissible: true);
    alreadyTryToConnect = true;
    print("SearchDeviceAndConnect");
    await disconnectAllBluetoothDevices();
    print("disconnectAllBluetoothDevices completed");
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
      await Future.delayed(Duration(milliseconds: 10));

      print('startScan');
      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: SCAN_TIMEOUT_SECONDS),
      );
      print('startScan1');

      _scanSubscription = FlutterBluePlus.scanResults.listen(
            (results) async {
          print('startScan2');

          for (ScanResult result in results) {
            final deviceName = result.device.platformName;
            String deviceId = result.device.remoteId?.str ?? 'Unknown';


            deviceId = getMacAddressFromManufacturerData(result.advertisementData.manufacturerData);

            print('deviceName: $deviceName, deviceId: $deviceId');
            if (deviceId != 'Unknown') {
              deviceId = convertMacIdToUnderscoreFormat(deviceId);
            }

            if (deviceName
                .toUpperCase()
                .contains(DEVICE_SEARCH_KEY.toUpperCase())) {
              bool alreadyExists = _scanResults
                  .any((r) => r.device.remoteId == result.device.remoteId);

              if (!alreadyExists) {
                // print('searching Device :${deviceId.trim()}');

                _scanResults.add(result);

                if (deviceId.trim() == targetDeviceName) {
                  // print('found Device :${deviceId.trim()}');

                  await _cleanupScan();

                  // await _onConnectPressed(result.device);
                  await checkDevice(result.device,macId: deviceId);

                  return;
                } else {
                  // print(
                  //     'else Device : ${deviceId.trim()} target: ${targetDeviceName}');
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
        },
      );

      await Future.delayed(Duration(seconds: SCAN_TIMEOUT_SECONDS));
    } catch (e) {
      debugPrint("Bluetooth error: $e");
      DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.bluetoothError}');
    }
    finally{
      alreadyTryToConnect = false;
    }
  }

  Future<void> checkDevice(BluetoothDevice device,{required String macId}) async {
    try {
      print("Try to Connect this macID : $macId");
      await device.connect(timeout: Duration(seconds: 5));
      print("Try to Connect this macID : $macId 2");

      BluetoothConstants.connectedDevice = device;

      await sendPasswordToLogin(device,macId: macId);
    } catch (e) {
      try{
        print("Try to Connect this macID : $macId");
        await device.connect(timeout: Duration(seconds: 5));
        print("Try to Connect this macID : $macId 2");

        BluetoothConstants.connectedDevice = device;

        await sendPasswordToLogin(device,macId: macId);
      }catch(e)
      {

        await device.disconnect();
        print('Device Connect Failed');
      }
    }
  }

  Future<void> sendPasswordToLogin(
      BluetoothDevice device,{required String macId}) async {
    List<int>? nowPassword ;
    try {

      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      BluetoothConstants.characteristicForWrite =
      await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead =
      await getReadCharacteristic(device);

      String NewDeviceEmail = "";
      List<int> newEmailBytes = utf8.encode(NewDeviceEmail);
      List<int> newDeviceCommandBytes = [
        0x1B, 0x0A, 0x02, 0x05, 0x53,
        00,00,00,00,00,00,
        ...newEmailBytes,  // Add email bytes here
        0x0A
      ];
      await BluetoothConstants.characteristicForWrite!.write(newDeviceCommandBytes);
      print('first hit: email: $NewDeviceEmail and bytes :$newDeviceCommandBytes');
      await Future.delayed(const Duration(seconds: 1));
      Navigator.pop(context);
      ReadValue = await BluetoothConstants.characteristicForRead!.read();

      int length = ReadValue.length;
      bool isNewDevice = length>1? ReadValue[length-1]==0&&ReadValue[length-2]==0?true:false:false;



      if(isNewDevice){
        nowPassword =await showPasswordDialog(context);
        if(nowPassword==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          return;
        }
        passwordController.text = nowPassword!.map((t) => t.toString()).join();
        CustomAlertDialog()
            .showAlertCircular('${AppLocalizations.of(context)!.loading}');

        FaceLocalData.addDeviceCredential(widget.macId, passwordController.text);

        String email = LocalData.userEmail.toLowerCase();
        print('SetUp Device hit email: $email');

        List<int> emailBytes = utf8.encode(email);

        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x04, 0x53,
          ...nowPassword,
          ...emailBytes,  // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');
      }
      else
      {
        nowPassword =  await showSinglePasswordDialog(context);



        String email = LocalData.userEmail.toLowerCase();
        print('Device hit email: $email $nowPassword');
        if(nowPassword==null)
        {
          await BluetoothConstants.connectedDevice!.disconnect();
          DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.youDoNotGivePassword}');
          return;
        }
        passwordController.text = nowPassword!.map((t) => t.toString()).join();
        CustomAlertDialog()
            .showAlertCircular(AppLocalizations.of(context)!.loading);
        // Convert email to bytes
        List<int> emailBytes = utf8.encode(email);

        // Create command bytes
        List<int> commandBytes = [
          0x1B, 0x0A, 0x02, 0x05, 0x53,
          ...nowPassword,
          ...emailBytes,  // Add email bytes here
          0x0A
        ];

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);
        await Future.delayed(const Duration(seconds: 1));
        ReadValue = await BluetoothConstants.characteristicForRead!.read();
        print('input: commandBytes : $commandBytes');
        print('output: commandBytes : $ReadValue');


      }

      if ((ReadValue.length<7&&ReadValue.last==0)||(ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 0)) {


       await  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>FaceCommandList(bDevice: device,macId: macId,)));
       rememberPasswordSet();
       disconnectAllBluetoothDevices();

        // Navigator.pop(context);
      } else if (ReadValue.length >= 7 && ReadValue[5] == 0 && ReadValue[6] == 1) {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.youDontHavePermission}");
      } else if (ReadValue.length >= 7 && ReadValue[5] == 1 && ReadValue[6] == 0) {
        await BluetoothConstants.connectedDevice!.disconnect();

        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
      } else {
        await BluetoothConstants.connectedDevice!.disconnect();
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: "${AppLocalizations.of(context)!.invalidCredentials}");
      }

    } catch (e) {
      Navigator.pop(context);

      DSnackBar.errorSnackBar(
        title: "${AppLocalizations.of(context)!.somethingWentWrong}",
      );

    }




    // await BluetoothConstants.connectedDevice!.disconnect();
    // print('disConnect:tht');

  }

  Future<List<int>?> showPasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();

    bool _isPasswordVisible = false;
    bool _isConfirmPasswordVisible = false;
    print("dialog open ");

    return await showDialog<List<int>>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                child: Text(
                  "${AppLocalizations.of(context)!.setPassword}",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          TextFormField(
                            controller: passwordController,
                            obscureText: !_isPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,       // only numbers
                              LengthLimitingTextInputFormatter(6),          // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)!.password}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Confirm Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !_isConfirmPasswordVisible,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,       // only numbers
                              LengthLimitingTextInputFormatter(6),          // max 6 digits
                            ],
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.all(10),
                              floatingLabelBehavior:
                              FloatingLabelBehavior.never,
                              labelText: "${AppLocalizations.of(context)!.confirmPassword}",
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _isConfirmPasswordVisible =
                                !_isConfirmPasswordVisible;
                              });
                            },
                            icon: Icon(
                              _isConfirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.white,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // return null if cancelled
                        },
                        child: Text("${AppLocalizations.of(context)!.cancel}",style: TextStyle(color:DColors.primary),),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          if (passwordController.text ==
                              confirmPasswordController.text) {
                            List<int> now = passwordController.text
                                .split('')
                                .map((e) => int.parse(e))
                                .toList();

                            Navigator.pop(context, now); // return List<int>
                          } else {
                            DSnackBar.errorSnackBar(
                                title: AppLocalizations.of(context)!.mismatchedPassword);
                          }
                        },
                        child: Text("${AppLocalizations.of(context)!.save}"),
                      ),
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

  Future<List<int>?> showSinglePasswordDialog(BuildContext context) async{
    final formKey = GlobalKey<FormState>();
    // TextEditingController passwordController = TextEditingController();
    bool _isPasswordVisible = false;

    return showDialog(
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
                ),
              ),
              content: Form(
                key: formKey,
                child: Container(
                  height: MediaQuery.of(context).size.height / 15,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_isPasswordVisible,
                        keyboardType: TextInputType.text,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,       // only numbers
                          LengthLimitingTextInputFormatter(6),          // max 6 digits
                        ],
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(10),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          labelText: "${AppLocalizations.of(context)!.password}",
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.white,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          Navigator.pop(context); // Cancel
                        },
                        child: Text("${AppLocalizations.of(context)!.cancel}",style: TextStyle(color:DColors.primary),),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: DColors.primary,
                          minimumSize: Size(double.infinity, 44),
                        ),
                        onPressed: () {
                          List<int> now = passwordController.text
                              .split('')
                              .map((e) => int.parse(e))
                              .toList();

                          Navigator.pop(context, now);
                        },
                        child: Text("${AppLocalizations.of(context)!.logIn}"),
                      ),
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

}

