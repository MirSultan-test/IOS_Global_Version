import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../../../common_function/style/app_bar/app_bar.dart';
import '../../../../../../common_function/style/button/primary_button.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../../../../utility/local_storage/local_data.dart';
import '../../../../../../utility/snackbar_toast/snack_bar.dart';
import '../../../../localData/face_localdata.dart';

class FaceDeviceReset extends StatefulWidget {
  final BluetoothDevice bDevice;
  const FaceDeviceReset({super.key,required this.bDevice});

  @override
  State<FaceDeviceReset> createState() => _FaceDeviceResetState();
}

class _FaceDeviceResetState extends State<FaceDeviceReset> {
  List<int> ReadValue = [];
  @override
  Widget build(BuildContext context) {



    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar:
      DAppBar.appBar(context, "${AppLocalizations.of(context)!.deviceReset}"),
      body: Padding(
        padding: REdgeInsets.all(12.0),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSettingItem(context, '${AppLocalizations.of(context)!.deviceReset}',
                          '${AppLocalizations.of(context)!.changeToDefaults}', DIcons.device_reset, () async {
                            _showConfirmationDialog(context);
                          }),
                    ],
                  ),
                ),
              ),

              // Buttons Row at the Bottom
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: REdgeInsets.only(
            left: 32,
            right: 12,
            bottom: 12 + MediaQuery.of(context).viewPadding.bottom),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PrimaryButton(
                width: 114.w,
                height: DSizes.buttonHeight,
                onPressed: () {

                },
                tittleText: Text(AppLocalizations.of(context)!.next)),
          ],
        ),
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
                                }
                                else
                                {
                                  DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.notSuccessful}');
                                }
                              } catch (e) {
                                print('problem with reset device');
                              } finally {
                                disconnectAllBluetoothDevices();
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
    _connectAndResetDevice(bDevice);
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
  }
}
