import 'dart:convert';

import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/device_management_features/face_battery_status.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/device_management_features/face_set_password.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/views/admin_features/device_settings_features/device_management_features/face_time_and_date_set.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import 'face_device_reset.dart';

class FaceCommandList extends StatefulWidget {
  final BluetoothDevice bDevice;
  final String macId;
  static const routeName = '/command_list';
  const FaceCommandList({super.key,required this.bDevice,required this.macId});

  @override
  State<FaceCommandList> createState() => _FaceCommandListState();
}

class _FaceCommandListState extends State<FaceCommandList> {

  List<int> ReadValue = [];
  // Initialize rules list with localized strings
  List<String> rules(BuildContext context) {
    return [
      "${AppLocalizations.of(context)!.passwordSetting}",
      // "Device Reset",
      // "Battery Status",
      "${AppLocalizations.of(context)!.timeSettings}",
    ];
  }

  void _navigateToPage(BuildContext context, int ruleId) {
    Widget destination;

    switch (ruleId) {
      case 0:
        destination = FaceSetPassword(bDevice: widget.bDevice,macId: widget.macId,);
        break;
      case 1:
        destination =  FaceTimeAndDateSet(bDevice: widget.bDevice,);
        break;

      default:
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.failedToSet);
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.deviceSettings),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: rules(context).length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${index + 1}.  ', // Serial number
                                  style: const TextStyle(
                                      fontWeight: FontWeight
                                          .w500), // Bold font for serial number
                                ),
                                TextSpan(
                                  text: rules(context)[
                                  index], // Rule title from localized strings
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16.0),
                      ],
                    ),
                    onTap: () {
                      _navigateToPage(context, index);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: 20, left: 20, right: 20),
        child: Row(
          children: [

            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                   _showConfirmationDialog(context);


                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: DColors.primary,
                  padding: EdgeInsets.symmetric(
                    vertical: 10.sp,
                    horizontal: 20.sp,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  side: BorderSide(color: DColors.primary),
                ),
                child: Text(
                  "${AppLocalizations.of(context)!.resetDevice}",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: DColors.white,
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
  void _showConfirmationDialog(BuildContext context) {
    bool _isLoading = false;
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, dSetState) {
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
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DColors.primary.withOpacity(0.1),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          DIcons.sure,
                          height: 30.sp,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title text
                    Text(
                      '${AppLocalizations.of(context)!.areYouSure}?',
                      style: TextStyle(
                        fontSize:
                        Theme.of(context).textTheme.titleMedium?.fontSize,
                        fontWeight:
                        Theme.of(context).textTheme.titleMedium?.fontWeight,
                        color: DColors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description text
                    Text(
                      '${AppLocalizations.of(context)!.doYouWantToResetThisDevice} ?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize:
                        Theme.of(context).textTheme.labelSmall?.fontSize,
                        fontWeight:
                        Theme.of(context).textTheme.labelSmall?.fontWeight,
                        color: DColors.black.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Reset button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () async {
                              dSetState(() {
                                _isLoading = true;
                                print('_loading : $_isLoading');
                              });

                              try {
                                await resetDevice(widget.bDevice);

                                Navigator.pop(context);
                                if(ReadValue.last==0)
                                {

                                  DSnackBar.successSnackBar(title: '${AppLocalizations.of(context)!.deviceResetSuccessfully}');
                                  Navigator.pop(context);
                                }
                                else
                                {
                                  DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.notSuccessful}');
                                }

                              } catch (e) {
                                print('problem with reset device');
                              } finally {
                                dSetState(() {
                                  _isLoading = false;
                                });
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                    width: 1, color: DColors.primary),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ).copyWith(
                              side: MaterialStateProperty.all(
                                BorderSide(width: 1, color: DColors.primary),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: DColors.primary,
                                backgroundColor: DColors.white,
                                strokeWidth: 2,

                              ),
                            )
                                :  Text('${AppLocalizations.of(context)!.reset}'),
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
                            child:  Text('${AppLocalizations.of(context)!.cancel}'),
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
      },
    );
  }

  Future<void> resetDevice(BluetoothDevice bDevice) async{
    await _connectAndResetDevice(bDevice);
  }

  Future<void>_connectAndResetDevice(BluetoothDevice device) async{
    try{
      if(!device.isConnected)
        {
          await device.connect();
        }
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

  }
}
