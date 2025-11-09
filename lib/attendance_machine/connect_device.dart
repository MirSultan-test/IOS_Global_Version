import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../common_function/style/input_field/input_field.dart';
import '../default/app_bar.dart';
import '../utility/constants/global_variable.dart';
import '../utility/popup_dialog/alert_dialog.dart';
import '../utility/snackbar_toast/snack_bar.dart';
import 'att_bt_main.dart';
import 'att_main.dart';
import 'command_tutorial/time_and_date_t.dart';
import 'utils/dstsupport.dart';

class ConnectDevice extends StatefulWidget {
  const ConnectDevice({super.key});

  @override
  State<ConnectDevice> createState() => _ConnectDeviceState();
}

class _ConnectDeviceState extends State<ConnectDevice> {
  bool loading = false;
  TimeOfDay _selectedTime = TimeOfDay.now();
  DateTime _selectedDate = DateTime.now();
  String? selectedTimeZone;
  int selectedTimeFormat = 24;
  List<String> timeZones = [];

  Future<void> _setTimeDate() async {
    try {
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      tz.initializeTimeZones();
      int hour = _selectedTime.hour;
      int minute = _selectedTime.minute;
      int second = DateTime.now().second;

      int formatByte = 0x00;
      if (selectedTimeFormat == 12) formatByte = 0x01;

      print("🕒 Setting Time:");
      print("  Hour: $hour, Minute: $minute, Second: $second");
      print("  formatByte (hex): 0x${formatByte.toRadixString(16).toUpperCase()}");

      List<int> timeFormatCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x60, formatByte];
      print('formate command- $timeFormatCommand');
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(timeFormatCommand);

      List<int> timeCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x53,
        convertIntToHexStringInt(hour),
        convertIntToHexStringInt(minute),
        convertIntToHexStringInt(second),
        0x8
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(timeCommand);

      int year = _selectedDate.year - 2000;
      int month = _selectedDate.month;
      int day = _selectedDate.day;
      int dateFormat = 0x00;

      List<int> dateCommand = [
        0x1B, 0x0A, 0x02, 0x0D, 0x53, // header or constant values
        convertIntToHexStringInt(year),
        convertIntToHexStringInt(month),
        convertIntToHexStringInt(day),
        dateFormat
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(dateCommand);
      print("🕒 Setting Date:");

      final location = tz.getLocation(timeZoneMapping[selectedTimeZone!]!);

      final selectedTZDateTime = tz.TZDateTime(
        location,
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
        DateTime.now().second,
      );

      print("Friendly Name: $selectedTimeZone");
      print("IANA Zone: ${timeZoneMapping[selectedTimeZone!]}");
      final isDst = await checkDSTStatus(selectedTZDateTime, selectedTimeZone!);
      print(isDst.toString());
      int dstByte = isDst ? 0x01 : 0x00;

      List<int> isDstCommand = [
        0x1B,
        0x0A,
        0x02,
        0x0C,
        0x53,
        0x24,
        0x60,
        0x62,
        dstByte & 0xFF,
      ];
      await Future.delayed(Duration(milliseconds: 20));
      await characteristic.write(isDstCommand);

      print("🕒 Setting Dst:");
      print(isDstCommand.toString());

      if (isDst) {
        int utcByte = friendlyToUTCByteDst[selectedTimeZone] ?? 0x20;
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, utcByte];
        await characteristic.write(utcCommand);
        print("✅ Sent UTC command: $utcCommand");
      } else {
        int utcByte = friendlyToUTCByte[selectedTimeZone] ?? 0x1C;
        List<int> utcCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x53, 0x24, 0x60, 0x61, utcByte];
        await characteristic.write(utcCommand);
        print("✅ Sent UTC command: $utcCommand");
      }
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _loadTimeZones() async {
    timeZones = timeZoneMapping.keys.toList();

    // Check 24h format
    selectedTimeFormat = await nativePlatform.invokeMethod('is24HourFormat') ? 24 : 12;

    final now = DateTime.now();
    final String deviceTz = now.timeZoneName; // e.g., "HST"

    final Map<String, String> tzAbbrMapping = {
      "HST": "Hawaii Standard Time Zone",
      "AKST": "Alaska Time Zone",
      "AKDT": "Alaska Time Zone",
      "PST": "Pacific Time Zone",
      "PDT": "Pacific Time Zone",
      "MST": "Mountain Time Zone",
      "MDT": "Mountain Time Zone",
      "CST": "Central Time Zone",
      "CDT": "Central Time Zone",
      "EST": "Eastern Time Zone",
      "EDT": "Eastern Time Zone",
    };

    // Match the device timezone
    selectedTimeZone = tzAbbrMapping.containsKey(deviceTz) ? tzAbbrMapping[deviceTz]! : timeZones.first;
    print("Selected TimeZone: $selectedTimeZone");
  }

  @override
  void initState() {
    super.initState();
    fetchAndStartScan(context);
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _onConnectPressed(BluetoothDevice device) {
    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.waitingToConnect);
    });
    loading = true;
    checkDevice(device);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
        StreamBuilder<bool>(
          stream: FlutterBluePlus.isScanning,
          builder: (context, snapshot) {
            bool isScanning = snapshot.data ?? false;
            return IconButton(
              icon: Image.asset('assets/icons/refresh.png', width: 20.0, height: 20.0),
              onPressed: () async {
                if (isScanning) {
                  await FlutterBluePlus.stopScan();
                  await fetchAndStartScan(context);
                } else {
                  await fetchAndStartScan(context);
                }
              },
            );
          },
        ),
      ]),
      body: StreamBuilder<List<ScanResult>>(
        stream: FlutterBluePlus.scanResults,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting || snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.data!.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          } else {
            // Filter the scan results to only include devices with 'Atten' in the name
            final filteredResults = snapshot.data!.where((result) => result.device.name.contains('Atten')).toList();

            if (filteredResults.isEmpty) {
              return Center(child: Text(AppLocalizations.of(context)!.noDevicesFound));
            }

            return ListView.builder(
              itemCount: filteredResults.length,
              itemBuilder: (context, index) {
                final result = filteredResults[index];
                return Container(
                  margin: REdgeInsets.all(5),
                  padding: REdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: ListTile(
                    leading: Image.asset(
                      'assets/icons/att_icon.png',
                      width: 40.0,
                      height: 40.0,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      result.device.name.isNotEmpty ? result.device.name : AppLocalizations.of(context)!.unknownDevice,
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      result.device.id.toString(),
                      style: const TextStyle(
                        color: Colors.black87,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    dense: true,
                    trailing: GestureDetector(
                      onTap: () => !loading ? _onConnectPressed(result.device) : null,
                      child: Container(
                        height: MediaQuery.of(context).size.height / 20,
                        width: MediaQuery.of(context).size.width / 4.5,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.connect,
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  void checkDevice(BluetoothDevice device) async {
    try {
      if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
        await BluetoothConstants.connectedDevice!.disconnect();
        await Future.delayed(Duration(seconds: 2));
      }

      await device.connect(timeout: Duration(seconds: 10));
      BluetoothConstants.connectedDevice = device;

      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00];

      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      loading = false;
      Navigator.pop(context);

      if (value.last == 0) {
        setPasswordDialog(context);
      } else {
        checkPasswordDialog(context, device);
      }
    } catch (e) {
      //reconnect();
      loading = false;
      Navigator.pop(context);
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
      print("Error during Bluetooth connection: $e");
    }
  }

  void setPasswordDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool _isPasswordVisible = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Center(
                child: Text(
              AppLocalizations.of(context)!.setPassword,
              style: Theme.of(context).textTheme.titleSmall,
            )),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InputEditText(
                    controller: passwordController,
                    hintText: AppLocalizations.of(context)!.password,
                    textInputType: TextInputType.number,
                    isPass: !_isPasswordVisible,
                    inputFormatters: [LengthLimitingTextInputFormatter(6)],
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      icon: Image.asset(
                        _isPasswordVisible ? 'assets/icons/password_visible_icon.png' : 'assets/icons/pass_icon.png',
                        color: Colors.black,
                        width: 24.w,
                        height: 24.h,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppLocalizations.of(context)!.enterPassword;
                      }
                      if (value.length != 6) {
                        return AppLocalizations.of(context)!.lengthMustBe6;
                      }
                      if (value == '000000') {
                        return AppLocalizations.of(context)!.canNotUse000000;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  InputEditText(
                    controller: confirmPasswordController,
                    hintText: AppLocalizations.of(context)!.confirmPassword,
                    textInputType: TextInputType.number,
                    isPass: !_isPasswordVisible,
                    inputFormatters: [LengthLimitingTextInputFormatter(6)],
                    suffix: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                      icon: Image.asset(
                        _isPasswordVisible ? 'assets/icons/password_visible_icon.png' : 'assets/icons/pass_icon.png',
                        color: Colors.black,
                        width: 24.w,
                        height: 24.h,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppLocalizations.of(context)!.enterPassword;
                      }
                      if (value.length != 6) {
                        return AppLocalizations.of(context)!.lengthMustBe6;
                      }
                      if (value == '000000') {
                        return AppLocalizations.of(context)!.canNotUse000000;
                      }
                      return null;
                    },
                  ),
                  // Container(
                  //   height: MediaQuery.of(context).size.height / 15,
                  //   decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(10)),
                  //   child: Stack(alignment: Alignment.centerRight, children: <Widget>[
                  //     TextFormField(
                  //       controller: passwordController,
                  //       keyboardType: TextInputType.number,
                  //       inputFormatters: [
                  //         LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                  //       ],
                  //       obscureText: _isPasswordVisible,
                  //       decoration: InputDecoration(
                  //         contentPadding: EdgeInsets.all(10),
                  //         floatingLabelBehavior: FloatingLabelBehavior.never,
                  //         labelText: AppLocalizations.of(context)!.password,
                  //       ),
                  //       validator: (value) {
                  //         if (value == null || value.isEmpty) {
                  //           return AppLocalizations.of(context)!.enterPassword;
                  //         }
                  //         if (value.length != 6) {
                  //           return AppLocalizations.of(context)!.lengthMustBe6;
                  //         }
                  //         if (value == '000000') {
                  //           return AppLocalizations.of(context)!.canNotUse000000;
                  //         }
                  //         return null;
                  //       },
                  //     ),
                  //     IconButton(
                  //       onPressed: () {
                  //         setState(() {
                  //           _isPasswordVisible = !_isPasswordVisible;
                  //         });
                  //       },
                  //       icon: Icon(
                  //         _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  //         color: Colors.black,
                  //       ),
                  //     )
                  //   ]),
                  // ),
                  // const SizedBox(
                  //   height: 20,
                  // ),
                  // Container(
                  //   height: MediaQuery.of(context).size.height / 15,
                  //   decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(10)),
                  //   child: Stack(alignment: Alignment.centerRight, children: <Widget>[
                  //     TextFormField(
                  //       controller: confirmPasswordController,
                  //       obscureText: _isPasswordVisible,
                  //       keyboardType: TextInputType.number,
                  //       inputFormatters: [
                  //         LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                  //       ],
                  //       decoration: InputDecoration(
                  //         contentPadding: EdgeInsets.all(10),
                  //         floatingLabelBehavior: FloatingLabelBehavior.never,
                  //         labelText: AppLocalizations.of(context)!.confirmPassword,
                  //         suffixIcon: Image.asset(
                  //           'assets/icons/pass_icon.png',
                  //           color: Colors.black,
                  //           width: 50,
                  //         ),
                  //       ),
                  //       validator: (value) {
                  //         if (value == null || value.isEmpty) {
                  //           return AppLocalizations.of(context)!.confirmPassword;
                  //         }
                  //         if (value.length != 6) {
                  //           return AppLocalizations.of(context)!.lengthMustBe6;
                  //         }
                  //         if (value == '000000') {
                  //           return AppLocalizations.of(context)!.canNotUse000000;
                  //         }
                  //         if (value != passwordController.text) {
                  //           return AppLocalizations.of(context)!.passwordNotMatch;
                  //         }
                  //         return null;
                  //       },
                  //     ),
                  //     IconButton(
                  //       onPressed: () {
                  //         setState(() {
                  //           _isPasswordVisible = !_isPasswordVisible;
                  //         });
                  //       },
                  //       icon: Icon(
                  //         _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  //         color: Colors.black,
                  //       ),
                  //     )
                  //   ]),
                  // ),
                ],
              ),
            ),
            actions: [
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width / 1.6,
                  child: PrimaryButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        // Connect to the device and send the password
                        BluetoothConstants.connectedDevice!.connect().then((_) async {
                          String password = passwordController.text;
                          List<int> passwordBytes = password.split('').map(int.parse).toList();
                          List<int> commandBytes = [
                            0x1B, 0x0A, 0x02, 0x04, 0x53, // Fixed header
                            ...passwordBytes
                          ];

                          try {
                            await BluetoothConstants.characteristicForWrite!.write(commandBytes);

                            await BluetoothConstants.characteristicForWrite!.write(commandBytes);

                            List<int> value = await BluetoothConstants.characteristicForRead!.read();

                            if (value.last == 0) {
                              final prefs = await SharedPreferences.getInstance();
                              prefs.setString('savedPassword', passwordController.text);
                              Navigator.pop(context);
                              BluetoothConstants.isConnected = true;
                              BluetoothConstants.isConnectedAttendance = true;
                              isBluetooth = true;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TimeDateSetupT(),
                                ),
                              );
                            } else {
                              Navigator.pop(context);
                              //reconnect();
                              DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                            }
                          } catch (e) {
                            //reconnect();
                            // Handle any errors that occur while writing to the characteristic
                            Navigator.pop(context);
                            DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          }
                        });
                      }
                    },
                    height: DSizes.buttonHeight,
                    tittleText: Text(AppLocalizations.of(context)!.save),
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  void checkPasswordDialog(BuildContext context, BluetoothDevice device) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
    bool _isPasswordVisible = false;
    bool _rememberPassword = false;

    // Load saved password if available
    Future<void> loadSavedPassword() async {
      final prefs = await SharedPreferences.getInstance();
      String? savedPassword = prefs.getString('savedPassword');
      if (savedPassword != null) {
        passwordController.text = savedPassword;
        _rememberPassword = true;
      }
    }

    loadSavedPassword();

    showDialog(
      context: context,
      //barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(child: Text(AppLocalizations.of(context)!.enterPassword)),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InputEditText(
                      controller: passwordController,
                      hintText: AppLocalizations.of(context)!.password,
                      textInputType: TextInputType.number,
                      isPass: !_isPasswordVisible,
                      inputFormatters: [LengthLimitingTextInputFormatter(6)],
                      suffix: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Image.asset(
                          _isPasswordVisible ? 'assets/icons/password_visible_icon.png' : 'assets/icons/pass_icon.png',
                          color: Colors.black,
                          width: 24.w,
                          height: 24.h,
                        ),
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
                    // Password field
                    // Container(
                    //   height: MediaQuery.of(context).size.height / 15,
                    //   decoration:
                    //   BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(10)),
                    //   child: Stack(
                    //     alignment: Alignment.centerRight,
                    //     children: <Widget>[
                    //       TextFormField(
                    //         controller: passwordController,
                    //         obscureText: !_isPasswordVisible,
                    //         keyboardType: TextInputType.number,
                    //         inputFormatters: [
                    //           LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                    //         ],
                    //         decoration: InputDecoration(
                    //           contentPadding: EdgeInsets.all(10),
                    //           floatingLabelBehavior: FloatingLabelBehavior.never,
                    //           labelText: AppLocalizations.of(context)!.password,
                    //         ),
                    //         validator: (value) {
                    //           if (value == null || value.isEmpty) {
                    //             return AppLocalizations.of(context)!.enterPassword;
                    //           }
                    //           if (value.length != 6) {
                    //             return AppLocalizations.of(context)!.lengthMustBe6;
                    //           }
                    //           return null;
                    //         },
                    //       ),
                    //       IconButton(
                    //         onPressed: () {
                    //           setState(() {
                    //             _isPasswordVisible = !_isPasswordVisible;
                    //           });
                    //         },
                    //         icon: Icon(
                    //           _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    //           color: Colors.black,
                    //         ),
                    //       )
                    //     ],
                    //   ),
                    // ),
                    const SizedBox(height: 10),

                    // "Remember Password" checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberPassword,
                          onChanged: (bool? value) {
                            setState(() {
                              _rememberPassword = value ?? false;
                            });
                          },
                        ),
                        Text(AppLocalizations.of(context)!.rememberPassword),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              actions: [
                Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width / 1.6,
                    child: PrimaryButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          device.connect().then((_) async {
                            BluetoothConstants.connectedDevice = device;

                            String password = passwordController.text;
                            List<int> passwordBytes = password.split('').map(int.parse).toList();

                            List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];

                            try {
                              BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
                              BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

                              await BluetoothConstants.characteristicForWrite!.write(commandBytes);
                              List<int> value = await BluetoothConstants.characteristicForRead!.read();

                              if (value.last == 0) {
                                // Save the password if "Remember Password" is checked
                                if (_rememberPassword) {
                                  final prefs = await SharedPreferences.getInstance();
                                  prefs.setString('savedPassword', passwordController.text);
                                } else {
                                  // Remove saved password if unchecked
                                  final prefs = await SharedPreferences.getInstance();
                                  prefs.remove('savedPassword');
                                }

                                // Show a success message and navigate to the next screen
                                DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.passwordMatch);

                                BluetoothConstants.isConnected = true;
                                BluetoothConstants.isConnectedAttendance = true;

                                // Proceed to read machine time
                                await _compareTimeAndShowDialog(context);
                                isBluetooth = true;
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );

                                Navigator.pop(context);
                              } else {
                                // reconnect();
                                DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
                              }
                            } catch (e) {
                              // reconnect();
                              //Navigator.pop(context);
                              DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                            }
                          });
                        }
                      },
                      height: DSizes.buttonHeight,
                      tittleText: Text(AppLocalizations.of(context)!.connect),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _compareTimeAndShowDialog(BuildContext context) async {
    // Replace with your Bluetooth read time command
    List<int> readTimeCommand = [0x1B, 0x0A, 0x02, 0x0C, 0x41, 0x48, 0x4D, 0x53, 0x46];
    await BluetoothConstants.characteristicForWrite!.write(readTimeCommand);
    List<int> timeValue = await BluetoothConstants.characteristicForRead!.read();

    // Parse machine time (assuming received values are [hour, minute, second])
    int machineHour = convertGetValueToint(timeValue[5]);
    int machineMinute = convertGetValueToint(timeValue[6]);
    int machineSecond = convertGetValueToint(timeValue[7]); // Assuming second value exists

    DateTime machineDateTime = DateTime.now().copyWith(
      hour: machineHour,
      minute: machineMinute,
      second: machineSecond,
    );

    DateTime systemDateTime = DateTime.now();

    // Calculate the absolute difference in seconds
    int differenceInSeconds = machineDateTime.difference(systemDateTime).inSeconds.abs();

    if (differenceInSeconds > 60) {
      // Show dialog if the time difference exceeds ±30 seconds
      Future.delayed(Duration.zero, () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.timeMismatch),
              content: Text(AppLocalizations.of(context)!.doYouWantToAdjustYourMachineTime),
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
                    Navigator.pop(context);
                  },
                  child: Text(AppLocalizations.of(context)!.yes),
                ),
              ],
            );
          },
        );
      });
    }

    return;
  }

  Future<void> _setCurrentSystemTime() async {
    await _loadTimeZones();
    await _setTimeDate();
  }
}
