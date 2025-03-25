import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../default/app_bar.dart';
import '../utility/popup_dialog/alert_dialog.dart';
import 'att_bt_main.dart';
import 'command_tutorial/time_and_date_t.dart';

class ConnectDevice extends StatefulWidget {
  const ConnectDevice({Key? key}) : super(key: key);

  @override
  State<ConnectDevice> createState() => _ConnectDeviceState();
}

class _ConnectDeviceState extends State<ConnectDevice> {
  bool loading = false;
  bool isFirst =false;

  @override
  void initState() {
    super.initState();
    fetchAndStartScan();
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  // Future<void> fetchAndStartScan() async {
  //   await _requestPermissions(); // Request necessary permissions
  //   try {
  //     await FlutterBluePlus.startScan(
  //       timeout: const Duration(seconds: 4),
  //       androidUsesFineLocation: false,
  //     );
  //   } catch (e) {
  //     Toaster.error(AppLocalizations.of(context)!.failedToPick);
  //   }
  // }

  Future<void> fetchAndStartScan() async {
    await _requestPermissions(); // Request necessary permissions
    if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
      await BluetoothConstants.connectedDevice!.disconnect();
      await Future.delayed(const Duration(seconds: 1));
    }

    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.searching);
    });


    try {
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 4),
        androidUsesFineLocation: false,
      );
      await Future.delayed(const Duration(seconds: 4));
     if(!isFirst)
      {
          isFirst = true;
          await FlutterBluePlus.startScan(
            timeout: const Duration(seconds: 4),
            androidUsesFineLocation: false,
          );
          await Future.delayed(const Duration(seconds: 1));
      }
      setState(() {});
      Navigator.of(context).pop();
    } catch (e) {
      Toaster.error(AppLocalizations.of(context)!.failedToPick);
    }
  }

  // Show the password dialog directly
  void _onConnectPressed(BluetoothDevice device) {
    loading = true;
    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.waitingToConnect);
    });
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
              icon: Image.asset(
                'assets/icons/refresh.png',
                width: 20.0,
                height: 20.0,
              ),
              onPressed: () {
                if (isScanning) {
                  FlutterBluePlus.stopScan();
                } else {
                  fetchAndStartScan();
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
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  child: ListTile(
                    leading: Image.asset(
                      'assets/icons/att_icon.png',
                      width: 40.0,
                      height: 40.0,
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
    if (BluetoothConstants.connectedDevice != null && BluetoothConstants.connectedDevice!.isConnected) {
      await BluetoothConstants.connectedDevice!.disconnect();
      await Future.delayed(Duration(seconds: 5));
    }

    device.connect().then((_) async {
      BluetoothConstants.connectedDevice = device;

      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x05, 0x53, // Fixed header
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00
      ];

      try {
        BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
        BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

        await BluetoothConstants.characteristicForWrite!.write(commandBytes);

        List<int> value = await BluetoothConstants.characteristicForRead!.read();

        loading = false;

        Navigator.of(context).pop();

        if (value.last == 0) {
          setPasswordDialog(context);
        } else {
          checkPasswordDialog(context, device);
        }
      } catch (e) {
        reconnect();
        loading = false;
        // Handle any errors that occur while writing to the characteristic
        Navigator.pop(context);
        //Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
      }
    }).catchError((e) {
      // Handle connection errors
      Navigator.pop(context);
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    });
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
            title: Center(child: Text(AppLocalizations.of(context)!.setPassword)),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height / 15,
                    decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(10)),
                    child: Stack(alignment: Alignment.centerRight, children: <Widget>[
                      TextFormField(
                        controller: passwordController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                        ],
                        obscureText: _isPasswordVisible,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(10),
                          border: InputBorder.none,
                          labelText: AppLocalizations.of(context)!.password,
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
                      )
                    ]),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height / 15,
                    decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(10)),
                    child: Stack(alignment: Alignment.centerRight, children: <Widget>[
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: _isPasswordVisible,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(6), // Limit input to 6 digits
                        ],
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.all(10),
                          border: InputBorder.none,
                          labelText: AppLocalizations.of(context)!.confirmPassword,
                          suffixIcon: Image.asset(
                            'assets/icons/pass_icon.png',
                            color: Colors.black,
                            width: 50,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)!.confirmPassword;
                          }
                          if (value.length != 6) {
                            return AppLocalizations.of(context)!.lengthMustBe6;
                          }
                          if (value == '000000') {
                            return AppLocalizations.of(context)!.canNotUse000000;
                          }
                          if (value != passwordController.text) {
                            return AppLocalizations.of(context)!.passwordNotMatch;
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
                      )
                    ]),
                  ),
                ],
              ),
            ),
            actions: [
              Center(
                child: Container(
                  width: MediaQuery.of(context).size.width / 1.6,
                  child: ElevatedButton(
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
                              // Show a success message and navigate to the next screen
                              Navigator.pop(context);
                              Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
                              BluetoothConstants.isConnected = true;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TimeDateSetupT(),
                                ),
                              );
                            } else {
                              Navigator.pop(context);
                              reconnect();
                              Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                            }
                          } catch (e) {
                            reconnect();
                            // Handle any errors that occur while writing to the characteristic
                            Navigator.pop(context);
                            Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          }
                        }).catchError((e) {
                          reconnect();
                          // Handle connection errors
                          Navigator.pop(context);
                          Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                        });
                      }
                    },
                    child: Text(AppLocalizations.of(context)!.save),
                  ),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  Future<void> _requestPermissions() async {
    // Check the current status of the permissions.
    final bluetoothScanStatus = await Permission.bluetoothScan.status;
    final bluetoothConnectStatus = await Permission.bluetoothConnect.status;
    final locationStatus = await Permission.location.status;

    print('Bluetooth Scan Permission: $bluetoothScanStatus');
    print('Bluetooth Connect Permission: $bluetoothConnectStatus');
    print('Location Permission: $locationStatus');

    // Request permissions if not granted
    if (!bluetoothScanStatus.isGranted) {
      final bluetoothScanRequest = await Permission.bluetoothScan.request();
      print('Bluetooth Scan Request: $bluetoothScanRequest');
    }

    if (!bluetoothConnectStatus.isGranted) {
      final bluetoothConnectRequest = await Permission.bluetoothConnect.request();
      print('Bluetooth Connect Request: $bluetoothConnectRequest');
    }

    if (!locationStatus.isGranted) {
      final locationRequest = await Permission.location.request();
      print('Location Request: $locationRequest');
    }

    // Check if any permissions are permanently denied
    if (bluetoothScanStatus.isPermanentlyDenied ||
        bluetoothConnectStatus.isPermanentlyDenied ||
        locationStatus.isPermanentlyDenied) {
      // Guide the user to app settings
      Toaster.error('Permissions are permanently denied. Please enable them in settings.');
      openAppSettings();
    }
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
                    // Password field
                    Container(
                      height: MediaQuery.of(context).size.height / 15,
                      decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(10)),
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
                              border: InputBorder.none,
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
                          )
                        ],
                      ),
                    ),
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
                    child: ElevatedButton(
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          device.connect().then((_) async {
                            BluetoothConstants.connectedDevice = device;

                            String password = passwordController.text;
                            print("test $password");
                            List<int> passwordBytes = password.split('').map(int.parse).toList();

                            List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];

                            print('check command $commandBytes');

                            try {
                              BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
                              BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

                              await BluetoothConstants.characteristicForWrite!.write(commandBytes);
                              List<int> value = await BluetoothConstants.characteristicForRead!.read();

                              print(value);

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
                                Toaster.success(AppLocalizations.of(context)!.passwordMatch);

                                BluetoothConstants.isConnected = true;

                                // Proceed to read machine time
                                await _compareTimeAndShowDialog(context);

                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );

                                Navigator.pop(context);
                              } else {
                                reconnect();
                                Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                              }
                            } catch (e) {
                              reconnect();
                              //Navigator.pop(context);
                              Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                            }
                          }).catchError((e) {
                            reconnect();
                            //Navigator.pop(context);
                            Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          });
                        }
                      },
                      child: Text(AppLocalizations.of(context)!.connect),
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
    TimeOfDay now = TimeOfDay.now();
    List<int> timeCommand = [
      0x1B, 0x0A, 0x02, 0x0C, 0x53, // constant values
      convertIntToHexStringInt(now.hour), convertIntToHexStringInt(now.minute), convertIntToHexStringInt(DateTime.now().second),
      0x02
    ];
    await BluetoothConstants.characteristicForWrite!.write(timeCommand);
    Toaster.success(AppLocalizations.of(context)!.setSuccessfully);
    return;
  }
}
