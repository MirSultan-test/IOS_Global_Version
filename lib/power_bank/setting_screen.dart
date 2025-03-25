import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../default/toaster.dart';
import 'find_device_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  String? password = '000000';

  TextEditingController swController = TextEditingController();
  TextEditingController ssController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController conFirmPasswordController = TextEditingController();
  List<String> ringtoneOptions = [];
  String selectedRingtone = '';

  bool isExpandedRingtone = false;
  bool isExpandedAwakeSleep = false;
  bool isExpandedPassword = false;

  String deviceName = "";

  @override
  void initState() {
    getData();
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    swController.dispose();
    ssController.dispose();
    nameController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App is minimized, disconnect Bluetooth
      running = false;
      BluetoothConstants.connectedDevice?.disconnect();
    }
  }

  void getData() async {
    final prefs = await SharedPreferences.getInstance();
    password = prefs.getString('savedPasswordPower');
    selectedRingtone = ringtoneOptions.isNotEmpty ? ringtoneOptions[0] : '';

    if (BluetoothConstants.connectedDevice != null) {
      deviceName = BluetoothConstants.connectedDevice!.platformName
          .split('(BLE)')
          .first
          .trim()
          .substring(0, BluetoothConstants.connectedDevice!.platformName.split('(BLE)').first.trim().length - 7);

      nameController.text = deviceName;
    } else {
      nameController.text = AppLocalizations.of(context)!.searching;
    }

    await readMusic();
    await readAwakeAndSleep();
  }

  @override
  Widget build(BuildContext context) {
    ringtoneOptions = [
      AppLocalizations.of(context)!.defaultValue,
      AppLocalizations.of(context)!.morningOverture,
      AppLocalizations.of(context)!.beatingHeart,
      AppLocalizations.of(context)!.starlightWaltz,
      AppLocalizations.of(context)!.mechanicalRhythm,
      AppLocalizations.of(context)!.chasingTheWind
    ];

    return WillPopScope(
      onWillPop: () async {
        BluetoothConstants.connectedDevice?.disconnect();
        running = false;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBar()),
        );
        return false;
      },
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            centerTitle: true,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
              ),
              onPressed: () async {
                BluetoothConstants.connectedDevice?.disconnect();
                running = false;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BottomNavBar(),
                  ),
                );
              },
            ),
            title: Text(
              AppLocalizations.of(context)!.settings,
              style: TextStyle(fontSize: 20.sp, color: Colors.black.withOpacity(0.6)),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: REdgeInsets.all(20),
                    height: 200.h,
                    child: Image.asset('assets/images/power_device.png'),
                  ),
                ),
                Padding(
                  padding: REdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.deviceDetails,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      Divider(thickness: 2),
                      ListTile(
                        title: Text(AppLocalizations.of(context)!.deviceName),
                        subtitle: BluetoothConstants.connectedDevice != null
                            ? Text(nameController.text.trim())
                            : Text(AppLocalizations.of(context)!.searching),
                        trailing: Icon(Icons.edit),
                        onTap: () {
                          _showNameChangeDialog(context);
                        },
                      ),
                      ListTile(
                        title: Text(AppLocalizations.of(context)!.bluetoothAddress),
                        subtitle: BluetoothConstants.connectedDevice != null
                            ? Text(BluetoothConstants.connectedDevice!.remoteId.toString())
                            : Text(AppLocalizations.of(context)!.searching),
                      ),
                      Text(
                        AppLocalizations.of(context)!.soundAndOthers,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      Divider(thickness: 2),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExpansionPanelList(
                            expansionCallback: (index, isExpanded) {
                              setState(() {
                                if (index == 0) {
                                  isExpandedRingtone = !isExpandedRingtone;
                                } else if (index == 1) {
                                  isExpandedAwakeSleep = !isExpandedAwakeSleep;
                                } else if (index == 2) {
                                  isExpandedPassword = !isExpandedPassword;
                                }
                              });
                            },
                            children: [
                              ExpansionPanel(
                                backgroundColor: Colors.grey.shade50,
                                headerBuilder: (context, isExpanded) {
                                  return ListTile(
                                    title: Text(
                                      AppLocalizations.of(context)!.setRingtone,
                                      softWrap: true,
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                    trailing: Text(
                                      selectedRingtone,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: true,
                                      style: TextStyle(
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  );
                                },
                                body: Column(
                                  children: ringtoneOptions.map((tone) {
                                    return RadioListTile<String>(
                                      title: Text(tone),
                                      value: tone,
                                      activeColor: Theme.of(context).primaryColor,
                                      groupValue: selectedRingtone,
                                      onChanged: (value) {
                                        setState(() {
                                          selectedRingtone = value!;
                                        });
                                        stopMusic();
                                        sendMidiCommand(selectedRingtone);
                                      },
                                    );
                                  }).toList(),
                                ),
                                isExpanded: isExpandedRingtone,
                              ),
                              ExpansionPanel(
                                backgroundColor: Colors.grey.shade50,
                                headerBuilder: (context, isExpanded) {
                                  return ListTile(
                                    title: Text(
                                      AppLocalizations.of(context)!.awakeAndSleepTimeSettings,
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  );
                                },
                                body: Column(
                                  children: [
                                    _buildTimeInputField(AppLocalizations.of(context)!.setAwakeTime, swController, true),
                                    _buildTimeInputField(AppLocalizations.of(context)!.setSleepTime, ssController, true),
                                  ],
                                ),
                                isExpanded: isExpandedAwakeSleep,
                              ),
                              ExpansionPanel(
                                backgroundColor: Colors.grey.shade50,
                                headerBuilder: (context, isExpanded) {
                                  return ListTile(
                                    title: Text(
                                      AppLocalizations.of(context)!.setPassword,
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  );
                                },
                                body: Column(
                                  children: [
                                    _buildTimeInputField(
                                        AppLocalizations.of(context)!.password, passwordController, false),
                                    _buildTimeInputField(
                                        '${AppLocalizations.of(context)!.confirm}  ${AppLocalizations.of(context)!.password}',
                                        conFirmPasswordController,
                                        false),
                                  ],
                                ),
                                isExpanded: isExpandedPassword,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 100),
              ],
            ),
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Container(
              color: Colors.white,
              child: Row(
                children: [
                  Flexible(
                    child: Padding(
                      padding: REdgeInsets.symmetric(horizontal: 12),
                      child: CancelButton(
                        height: 44.h,
                        tittle: AppLocalizations.of(context)!.removeDevice,
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();
                          if (BluetoothConstants.connectedDevice != null) {
                            running = false;
                            await BluetoothConstants.connectedDevice!.disconnect();
                            BluetoothConstants.isConnected = false;
                            BluetoothConstants.connectedDevice = null;
                          }
                          await prefs.remove('savedPasswordPower');
                          await prefs.remove('connectedDeviceId');
                          BluetoothConstants.isConnected = false;
                          setState(() {});
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => BottomNavBar()),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Flexible(
                    child: PrimaryButton(
                        height: 44.h,
                        onPressed: () async {
                          try {
                            bool success = false;

                            // Handle SW and SS values
                            final swValue = swController.text.trim();
                            final ssValue = ssController.text.trim();

                            if (swValue.isNotEmpty && ssValue.isNotEmpty) {
                              List<int> askCommandBytes = [
                                0x1B,
                                0x0A,
                                0x02,
                                0x01,
                                0x53,
                                0x57,
                                convertIntToHexStringInt(int.parse(swValue)),
                                0x00,
                                convertIntToHexStringInt(int.parse(ssValue)),
                              ];

                              var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

                              // Try sending the command
                              await characteristic.write(askCommandBytes);
                              success = true; // Mark success if SW/SS data is written
                            }

                            // Handle password change
                            final passValue = passwordController.text.trim();
                            final conPassValue = conFirmPasswordController.text.trim();

                            if (passValue.isNotEmpty && conPassValue.isNotEmpty && passValue.length == 6) {
                              if (passValue != conPassValue) {
                                Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                                return;
                              }

                              List<int> passwordBytes = passValue.split('').map(int.parse).toList();
                              List<int> commandBytes = [
                                0x1B, 0x0A, 0x02, 0x04, 0x53, // Fixed header
                                ...passwordBytes
                              ];

                              var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

                              await characteristic.write(commandBytes);

                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setString('savedPasswordPower', passValue);
                              success = true; // Mark success if password is updated
                            }

                            // Show success message only if there was an actual update
                            if (success) {
                              Toaster.success(
                                AppLocalizations.of(context)!.setSuccessfully,
                              );
                            }

                            // Update the UI state
                            setState(() {
                              isExpandedRingtone = false;
                              isExpandedAwakeSleep = false;
                              isExpandedPassword = false;
                            });
                          } catch (e) {
                            Toaster.error(
                              AppLocalizations.of(context)!.checkYourDeviceAndTryAgain,
                            );

                            // Optionally try reconnecting or show some loading state
                            setState(() {
                              isExpandedRingtone = false;
                              isExpandedAwakeSleep = false;
                              isExpandedPassword = false;
                            });
                          }
                        },
                        tittleText: Text(AppLocalizations.of(context)!.save)),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  readAwakeAndSleep() async {
    List<int> askCommandBytes = [
      0x1B,
      0x0A,
      0x02,
      0x01,
      0x41,
      0x57,
      0x53,
      0x53,
      0x53,
    ];

    var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

    await characteristic.write(askCommandBytes);
    await Future.delayed(Duration(seconds: 1));
    List<int> dateValue = await BluetoothConstants.characteristicForRead!.read();

    swController.text = convertIntToHex(dateValue[5]).toString();
    ssController.text = convertIntToHex(dateValue[7]).toString();

    setState(() {});
  }

  void stopMusic() async {
    if (BluetoothConstants.characteristicForWrite != null) {
      List<int> passwordBytes = password!.split('').map(int.parse).toList();

      // Command to stop music
      List<int> stopMusicCommand = [0x1B, 0x0B, 0x0F, 0x50, 0x42, 0x0B, ...passwordBytes, 0x0B, 0x00, 0x01, 0x0A];
      await BluetoothConstants.characteristicForWrite!.write(stopMusicCommand);
    }
  }

  readMusic() async {
    List<int> askCommandBytes = [
      0x1B,
      0x0A,
      0x02,
      0x16,
      0x41,
      0x46,
      0x54,
      0x4E,
    ];

    var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

    await characteristic.write(askCommandBytes);
    await Future.delayed(Duration(seconds: 1));
    List<int> dateValue = await BluetoothConstants.characteristicForRead!.read();

    print(dateValue.toString());

    String? newRingtone = determineRingtoneFromData(dateValue);
    if (newRingtone != null) {
      setState(() {
        selectedRingtone = newRingtone;
      });
    }
  }

  String? determineRingtoneFromData(List<int> data) {
    // Ensure the list is not empty
    if (data.isNotEmpty) {
      switch (data[6]) {
        case 38:
          return AppLocalizations.of(context)!.morningOverture;
        case 147:
          return AppLocalizations.of(context)!.beatingHeart;
        case 88:
          return AppLocalizations.of(context)!.starlightWaltz;
        case 114:
          return AppLocalizations.of(context)!.mechanicalRhythm;
        case 188:
          return AppLocalizations.of(context)!.chasingTheWind;

        default:
          return AppLocalizations.of(context)!.defaultValue;
      }
    }
    return AppLocalizations.of(context)!.defaultValue;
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
                  helperText: AppLocalizations.of(context)!.enter2To14Characters,
                  errorText: (nameController.text.length < 2 || nameController.text.length > 14)
                      ? AppLocalizations.of(context)!.nameMustBe2To14CharactersLong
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
                Flexible(child: CancelButton(height: 44, tittle: AppLocalizations.of(context)!.cancel)),
                const SizedBox(width: 16),
                Flexible(
                  child: PrimaryButton(
                      height: 44,
                      onPressed: () async {
                        try {
                          List<int> nameBytes = nameController.text.trim().codeUnits;
                          if (nameController.text.isEmpty) {
                            Toaster.error(AppLocalizations.of(context)!.nameMustBe2To14CharactersLong);
                            return;
                          }
                          deviceName = nameController.text;
                          SharedPreferences localStorage = await SharedPreferences.getInstance();
                          localStorage.setString("PowerBankName", nameController.text);

                          List<int> askCommandBytes = [
                            0x1B,
                            0x0B,
                            0x7F,
                            ...nameBytes,
                            0x0A,
                          ];

                          var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
                          print("ss=sss");
                          print(askCommandBytes);
                          await Future.delayed(Duration(seconds: 1));
                          await characteristic.write(askCommandBytes);

                          running = false;

                          //await BluetoothConstants.connectedDevice!.disconnect();
                          await Future.delayed(const Duration(seconds: 2));

                          await FlutterBluePlus.startScan(
                            timeout: const Duration(seconds: 4),
                            androidUsesFineLocation: false,
                          );

                          var subscription = FlutterBluePlus.scanResults.listen((results) async {
                            for (ScanResult r in results) {
                              if (r.device.remoteId == BluetoothConstants.connectedDevice!.remoteId) {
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

                          Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
                          Navigator.of(context).pop();
                        } catch (e) {
                          //Toaster.error('Error: ${e.toString()}');
                          Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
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

  Future<void> sendMidiCommand(String ringtone) async {
    Map<String, String> ringtoneMap = {
      AppLocalizations.of(context)!.defaultValue: "Ringtone 01",
      AppLocalizations.of(context)!.morningOverture: "Ringtone 02",
      AppLocalizations.of(context)!.beatingHeart: "Ringtone 03",
      AppLocalizations.of(context)!.starlightWaltz: "Ringtone 04",
      AppLocalizations.of(context)!.mechanicalRhythm: "Ringtone 05",
      AppLocalizations.of(context)!.chasingTheWind: "Ringtone 06",
    };

    String? ringtoneKey = ringtoneMap[ringtone];
    if (ringtoneKey == null) return;

    List<int> commandBytes;

    final prefs = await SharedPreferences.getInstance();
    switch (ringtoneKey) {
      case 'Ringtone 01':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x0a,
          0x8c,
          0x01,
          0xf4,
          0x00,
          0x00,
          0x01,
          0xf4,
          0x80,
          0x1e,
          0x64,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      case 'Ringtone 02':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x05,
          0x26,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0x20,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0xE0,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x06,
          0x20,
          0x00,
          0x64,
          0x00,
          0x00,
          0x00,
          0x32,
          0x05,
          0x26,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      case 'Ringtone 03':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0x93,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0xDB,
          0x02,
          0x58,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x02,
          0x93,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      case 'Ringtone 04':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0x58,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x72,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      case 'Ringtone 05':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x03,
          0x72,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0x58,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      case 'Ringtone 06':
        commandBytes = [
          0x1B,
          0x0A,
          0x02,
          0x16,
          0x53,
          0x02,
          0xBC,
          0x01,
          0x2C,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x02,
          0xBC,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x03,
          0x5C,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0xC8,
          0x03,
          0x10,
          0x00,
          0xC8,
          0x00,
          0x00,
          0x00,
          0x64,
          0x80,
          0xf0
        ];
        await prefs.setString('ringtone', ringtoneKey);
        break;
      default:
        return;
    }

    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

      await characteristic.write(commandBytes);
    } catch (e) {
      attemptReconnection(BluetoothConstants.connectedDevice!);
    }
  }

  Widget _buildTimeInputField(String label, TextEditingController controller, bool prefix) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12)),
          SizedBox(
            width: 120.w,
            height: 40.h,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: prefix ? null : 6,
              inputFormatters: prefix
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ]
                  : null,
              decoration: InputDecoration(
                contentPadding: REdgeInsets.symmetric(vertical: 3, horizontal: 3),
                counterText: '',
                suffixText: prefix ? AppLocalizations.of(context)!.sec : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> attemptReconnection(BluetoothDevice device, {int maxAttempts = 3}) async {
    int attempts = 0;
    bool reconnected = false;

    while (attempts < maxAttempts && !reconnected) {
      try {
        attempts++;

        if (device.isConnected) {
          await device.disconnect();
        }

        await Future.delayed(const Duration(seconds: 2));

        await FlutterBluePlus.startScan(
          timeout: const Duration(seconds: 4),
          androidUsesFineLocation: false,
        );

        var subscription = FlutterBluePlus.scanResults.listen((results) async {
          for (ScanResult r in results) {
            if (r.device.remoteId == device.remoteId) {
              await FlutterBluePlus.stopScan();
              await r.device.connect();
              BluetoothConstants.connectedDevice = r.device;
              reconnected = true;
              break;
            }
          }
        });

        await Future.delayed(const Duration(seconds: 4));
        await FlutterBluePlus.stopScan();
        subscription.cancel();

        if (reconnected) {
          break;
        } else {
          if (attempts < maxAttempts) {
            await Future.delayed(const Duration(seconds: 2));
          }
        }
      } catch (e) {
        if (attempts >= maxAttempts) {
          rethrow;
        }
      }
    }

    return reconnected;
  }
}
