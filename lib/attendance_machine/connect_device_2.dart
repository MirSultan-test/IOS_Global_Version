import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../default/app_bar.dart';
import 'att_bt_main.dart';
import 'command_tutorial/time_and_date_t.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ConnectDevice2 extends StatefulWidget {
  const ConnectDevice2({Key? key}) : super(key: key);

  @override
  State<ConnectDevice2> createState() => _ConnectDevice2State();
}

class _ConnectDevice2State extends State<ConnectDevice2> {
  String? targetDeviceId; // Holds the ID from QR code scan for auto-connection
  bool loading = false;
  bool isFirst =false;
  @override
  void initState() {
    super.initState();
    call();
  }

  void call() async {
    await _requestPermissions(); // Ensure permissions are requested early
    await _startQrScan(context); // Start QR scan on init
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan(); // Properly stop scanning
    super.dispose();
  }

  Future<void> _startQrScan(BuildContext context) async {
    setState(() {
      loading = true;
    });

    String scannedResult = await FlutterBarcodeScanner.scanBarcode(
      '#ff6666',
      'Cancel',
      true,
      ScanMode.QR,
    );

    if (scannedResult.contains('Atten')) {
      targetDeviceId = scannedResult; // Save scanned ID or name for matching

      if (targetDeviceId != null) {
        await _startDeviceScan();
      }
    } else {
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
      setState(() {
        loading = false;
      });
    }
  }

  // Future<void> _startDeviceScan() async {
  //   try {
  //     await _requestPermissions(); // Ensure Bluetooth and Location permissions are granted
  //
  //     await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
  //
  //     FlutterBluePlus.scanResults.listen((results) {
  //       for (var result in results) {
  //         List<String> parts = targetDeviceId!.split('\n');
  //         if (parts.length > 1) {
  //           String bluetoothAddress = parts[0].trim();
  //           String deviceAddress = result.device.name.toString().toUpperCase(); // Use device.id.id for Bluetooth address
  //
  //           if (deviceAddress == bluetoothAddress.toUpperCase()) {
  //             FlutterBluePlus.stopScan();
  //             _onConnectPressed(result.device);
  //             break;
  //           }
  //         }
  //       }
  //     });
  //   } catch (e) {
  //     Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
  //   }
  // }

  Future<void> _startDeviceScan() async {
    try {
      await BluetoothConstants.connectedDevice?.disconnect();
      await Future.delayed(Duration(seconds: 1));
      // Cancel previous listener if any
      //scanSubscription?.cancel();

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 4),
        androidUsesFineLocation: true,
      );

      if(!isFirst)
      {

        setState(() {
          isFirst = true;
        });
        await Future.delayed(Duration(seconds: 1));
        await FlutterBluePlus.startScan(
          timeout: const Duration(seconds: 4),
          androidUsesFineLocation: true,
        );
        await Future.delayed(Duration(seconds: 1));
      }
      bool deviceFound = false;
      List<String> parts = targetDeviceId!.split('\n');
      FlutterBluePlus.scanResults.listen((results) {
        // print("results");
        // print(targetDeviceId);
        //print(results);
        for (var result in results) {
          if (targetDeviceId != null) {
            print("aaaaaaaresult");
            print(result);
            if (parts.length > 1) {

              String bluetoothAddress = parts[1].trim();
              String bluetoothAttenName=parts[0].trim();
              // print("bluetoothAddress!!!!!!");
              // print(targetDeviceId);
              // print("targetDeviceId");
              // print(bluetoothAddress);

              if (result.device.remoteId.toString() == bluetoothAddress ||
                  result.device.platformName.toString() == bluetoothAttenName) {
                print("djkdjfkdjfkjdkfjkd");
                deviceFound = true;
                FlutterBluePlus.stopScan();
                _onConnectPressed(result.device);
                break;
              }
            }
          }
        }
      });

      // Wait for scan timeout
      await Future.delayed(const Duration(seconds: 5));

      if (!deviceFound) {
        setState(() => loading = false);
        Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        await Future.delayed(const Duration(milliseconds: 200));
        _startQrScan(context);
      }
    } catch (e) {
      setState(() => loading = false);
    }
  }

  void _onConnectPressed(BluetoothDevice device) async {
    setState(() {
      loading = true;
    });
    try {
      await checkDevice(device);
      print('Device connected: ${device.name}');
      // Proceed with your device communication here
    } catch (e) {
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    await Future.delayed(Duration(seconds: 1));
    try {
      await device.connect();
      Toaster.success(AppLocalizations.of(context)!.connected);
      BluetoothConstants.connectedDevice = device;

      List<int> commandBytes = [
        0x1B, 0x0A, 0x02, 0x05, 0x53, // Fixed header
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00
      ];

      // Perform write and read operations after connection
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      // Write command to device
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);

      // Read the response from the device
      List<int> value = await BluetoothConstants.characteristicForRead!.read();

      if (value.last == 0) {
        setPasswordDialog(context); // Show password dialog
      } else {
        checkPasswordDialog(context, device); // Check password
      }
    } catch (e) {
      reconnect();
      Navigator.pop(context);
      Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    } finally {
      setState(() {
        loading = false; // Hide loading after connection attempt
      });
    }
  }

  Future<void> _requestPermissions() async {
    var bluetoothStatus = await Permission.bluetooth.request();
    var locationStatus = await Permission.locationWhenInUse.request();

    if (bluetoothStatus.isDenied || locationStatus.isDenied) {
      Toaster.error(AppLocalizations.of(context)!.permissionDenied);
      setState(() {
        loading = false; // Stop loading if permissions are denied
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
        IconButton(
          icon: Image.asset(
            'assets/icons/refresh.png',
            width: 20.0,
            height: 20.0,
          ),
          onPressed: () {
            _startQrScan(context);
          }, // Refresh to restart scanning
        ),
      ]),
      body: loading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : Container(), // Empty container when not loading
    );
  }

  void setPasswordDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    loading = false;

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
                          print(value);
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
                            return AppLocalizations.of(context)!.enterPassword;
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
                              BluetoothConstants.connectedDevice!.disconnect();
                              Toaster.error(AppLocalizations.of(context)!.dataSavedSuccessfully);
                            }
                          } catch (e) {
                            reconnect();
                            Navigator.pop(context);
                            Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          }
                        }).catchError((e) {
                          reconnect();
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

  void checkPasswordDialog(BuildContext context, BluetoothDevice device) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
    bool _isPasswordVisible = false;
    bool _rememberPassword = false;
    loading = false;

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
                          // Connect to the device and send the password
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
                                Toaster.success(AppLocalizations.of(context)!.passwordMatch);

                                // Proceed to read machine time
                                await _compareTimeAndShowDialog(context);

                                BluetoothConstants.isConnected = true;

                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AttBtMain(),
                                  ),
                                );

                                Navigator.pop(context);
                              } else {
                                Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                              }
                            } catch (e) {
                              reconnect();
                              Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                            }
                          }).catchError((e) {
                            BluetoothConstants.connectedDevice!.disconnect();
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
