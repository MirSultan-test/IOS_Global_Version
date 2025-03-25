import 'dart:async';
import 'dart:core';
import 'package:com.grozziie.printer/power_bank/power_main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../default/app_bar.dart';
import '../../utility/popup_dialog/alert_dialog.dart';
import '../userDataModel/UserData.dart';

class ConnectDevicePower extends StatefulWidget {
  const ConnectDevicePower({super.key});

  @override
  State<ConnectDevicePower> createState() => _ConnectDevicePowerState();
}

class _ConnectDevicePowerState extends State<ConnectDevicePower> {
  bool loading = false;
  var tryConnectTimes = 0;
  int _seconds = 99;
  Timer? _timer;
  bool startCountDown = false;
  String? powerBankName;
  List<ScanResult> searchResults = [];
  String searchByKey = "Hero";
  bool isLoading = false;
  final List<ScanResult> _scanResults = [];
  bool isFirstCome = true;
  bool isSearching = false;
  List<int> ReadValue = [];
  @override
  void initState() {
    super.initState();
    getModifyName();
    fetchAndStartScan();
  }

  getModifyName() async {
    SharedPreferences localStorage = await SharedPreferences.getInstance();
    powerBankName = localStorage.getString("PowerBankName");
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> fetchAndStartScan() async {
    if (isSearching) {
      debugPrint("Already scanning. Please wait for the current scan to finish.");
      return;
    }

    isSearching = true;
    _scanResults.clear();
    setState(() {});

    // Wait for the widget tree to settle before showing the dialog
    Future.delayed(Duration.zero, () {
      CustomAlertDialog().showAlertCircular(AppLocalizations.of(context)!.searching);
    });

    try {
      FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

      FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          bool isIncludeSearch = false;
          if (powerBankName != null && powerBankName!.isNotEmpty) {
            if (result.device.platformName.toUpperCase().contains(searchByKey.toUpperCase()) ||
                result.device.platformName.toUpperCase().contains(powerBankName!.toUpperCase())) {
              isIncludeSearch = true;
            }
          } else {
            if (result.device.platformName.toUpperCase().contains(searchByKey.toUpperCase())) {
              isIncludeSearch = true;
            }
          }

          bool deviceExists =
          _scanResults.any((scanResult) => scanResult.device.platformName == result.device.platformName);

          if (!deviceExists && isIncludeSearch) {
            setState(() {
              _scanResults.add(result);
            });
          }
        }
      });

      await Future.delayed(const Duration(seconds: 5), () {
        FlutterBluePlus.stopScan();
        debugPrint("Scan stopped.");
      });

      await Future.delayed(const Duration(seconds: 2));

      debugPrint("Close all scan");
      Navigator.pop(context);

      isSearching = false;
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar5(AppLocalizations.of(context)!.connectDevice, context, actions: [
        IconButton(
            onPressed: () async {
              await searchDialog((filteredList) {
                setState(() {
                  searchResults = filteredList;
                  debugPrint('filteredList: $filteredList');
                });
              });
            },
            icon: const Icon(
              CupertinoIcons.search,
              color: Colors.black,
            )),
        IconButton(
            icon: Image.asset('assets/icons/refresh.png', width: 20.0, height: 20.0),
            onPressed: () async {
              loading = true;
              setState(() {});

              fetchAndStartScan();

              loading = false;
              setState(() {});
            }),
      ]),
      body: loading
          ? Center(
          child: Container(
            margin: const EdgeInsets.all(20),
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Lottie.asset('assets/animation/find.json'),
                if (startCountDown)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.center,
                      child: startCountDown
                          ? Text(
                        '$_seconds',
                        style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                      )
                          : SizedBox.shrink(),
                    ),
                  ),
              ],
            ),
          ))
          : _scanResults.isNotEmpty
          ? ListView.builder(
        itemCount: _scanResults.length,
        itemBuilder: (context, index) {
          final result = _scanResults[index];
          final deviceId = result.device.id.toString();
          String deviceName = result.device.platformName;

          return Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: ListTile(
              leading: Image.asset('assets/home/powerBank.png', width: 40.0, height: 40.0),
              title: Text(
                deviceName.isNotEmpty ? deviceName : AppLocalizations.of(context)!.unknownDevice,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                deviceId,
                style: const TextStyle(color: Colors.black87, overflow: TextOverflow.ellipsis),
              ),
              dense: true,
              trailing: GestureDetector(
                onTap: () => !loading ? _onConnectPressedFirst(result.device) : null,
                child: Container(
                  height: MediaQuery.of(context).size.height / 20,
                  width: MediaQuery.of(context).size.width / 4.5,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xffF2F5F7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)!.connect,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      )
          : Center(child: Text(AppLocalizations.of(context)!.noDevicesFound)),
    );
  }

  void _onConnectPressedFirst(BluetoothDevice device) async {
    tryConnectTimes = 0;
    setState(() => loading = true); // Start loading
    try {
      _startCountdown();
      await checkDevice(device);
    } catch (e) {
      await Future.delayed(const Duration(seconds: 7));
      setState(() => loading = false); // Stop loading
    }
  }

  Future<void> checkDevice(BluetoothDevice device) async {
    try {
      await device.connect();
      BluetoothConstants.connectedDevice = device;
      _timer?.cancel();
      startCountDown = false;
      loading = false;
      setState(() {});
      //==============
      checkPasswordDialog(context, device);
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      List<int> commandBytes = [0x00];
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      print("angenlddfdfdfdfd");
      //==================
    } catch (e) {
      tryConnectTimes++;
      if (tryConnectTimes < 10) {
        print("agnenl000000");
        // setState(() => loading = true);
        await Future.delayed(Duration(seconds: 2));
        await checkDevice(device);
        //_onConnectPressed(device);
      } else {
        print("agnenl11111");
        loading = false;
        _timer?.cancel();
        _seconds = 99;
        startCountDown = false;
        //tryConnectTimes = 0;
        setState(() {});
      }
    }
  }

  Future<void> SendPasswordToConnect(BluetoothDevice device, List<int> passwordBytes) async {
    try {
      print("angenl999900000");
      if (!device.isConnected) {
        print("angnel6666666");
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];

      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      await Future.delayed(const Duration(seconds: 1));
      ReadValue = await BluetoothConstants.characteristicForRead!.read();
      print("angenlReadValue");
      print(ReadValue);
    } catch (e) {
      print("angenl99998888888");
      tryConnectTimes++;
      if (tryConnectTimes < 10) {
        // setState(() => loading = true);
        await Future.delayed(Duration(seconds: 1));
        await SendPasswordToConnect(device, passwordBytes);
        //_onConnectPressed(device);
      } else {
        Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        //tryConnectTimes = 0;
        setState(() {});
      }
    }
  }

  void _startCountdown() {
    startCountDown = true;
    setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        _seconds--;
        if(_seconds<=1)
        {
          _seconds = 99;
        }
        setState(() {});
      } else {
        _timer?.cancel();
      }
    });
  }

  void checkPasswordDialog(BuildContext context, BluetoothDevice device) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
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
                        color: Colors.white,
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

                          _timer?.cancel();
                          _seconds = 99;
                          loading = false;
                          setState(() {});
                          Navigator.pop(context);
                        },
                        tittle: AppLocalizations.of(context)!.cancel,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Flexible(
                      child: PrimaryButton(
                        height: 44.h,
                        onPressed: () async {
                          tryConnectTimes = 0;
                          if (formKey.currentState!.validate()) {
                            String password = passwordController.text;
                            List<int> passwordBytes = password.split('').map(int.parse).toList();
                            ReadValue = [];

                            print("angenluuuuuu");
                            await SendPasswordToConnect(device, passwordBytes);

                            print("angenlpppppp");
                            if (ReadValue.last == 0) {
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setString('savedPasswordPower', passwordController.text);
                              await prefs.setString(
                                  'connectedDeviceId', BluetoothConstants.connectedDevice!.remoteId.toString());

                              UserData.powerPassword = passwordController.text;
                              BluetoothConstants.isConnected = true;

                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PowerMain(),
                                  ));
                            } else {
                              Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                            }
                          }
                          // if (formKey.currentState!.validate()) {
                          //   if (device.isConnected) {
                          //     BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
                          //     BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);
                          //     String password = passwordController.text;
                          //     List<int> passwordBytes = password.split('').map(int.parse).toList();
                          //
                          //     List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];
                          //
                          //     try {
                          //       await BluetoothConstants.characteristicForWrite!.write(commandBytes);
                          //       await Future.delayed(const Duration(seconds: 1));
                          //       List<int> value = await BluetoothConstants.characteristicForRead!.read();
                          //
                          //       if (value.last == 0) {
                          //         final prefs = await SharedPreferences.getInstance();
                          //         await prefs.setString('savedPasswordPower', passwordController.text);
                          //         await prefs.setString(
                          //             'connectedDeviceId', BluetoothConstants.connectedDevice!.remoteId.toString());
                          //
                          //         LocalData.powerPassword = passwordController.text;
                          //         BluetoothConstants.isConnected = true;
                          //
                          //         Navigator.pop(context);
                          //         Navigator.pushReplacement(
                          //             context,
                          //             MaterialPageRoute(
                          //               builder: (context) => PowerMain(),
                          //             ));
                          //       } else {
                          //         reconnect();
                          //         Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                          //       }
                          //     } catch (e) {
                          //       reconnect();
                          //       Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          //     }
                          //   } else {
                          //     device.connect().then((_) async {
                          //       BluetoothConstants.connectedDevice = device;
                          //       BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
                          //       BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);
                          //       String password = passwordController.text;
                          //       List<int> passwordBytes = password.split('').map(int.parse).toList();
                          //
                          //       List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];
                          //
                          //       try {
                          //         await BluetoothConstants.characteristicForWrite!.write(commandBytes);
                          //         await Future.delayed(const Duration(seconds: 1));
                          //         List<int> value = await BluetoothConstants.characteristicForRead!.read();
                          //
                          //         print(value);
                          //
                          //         if (value.last == 0) {
                          //           final prefs = await SharedPreferences.getInstance();
                          //           await prefs.setString('savedPasswordPower', passwordController.text);
                          //           await prefs.setString(
                          //               'connectedDeviceId', BluetoothConstants.connectedDevice!.remoteId.toString());
                          //
                          //           LocalData.powerPassword = passwordController.text;
                          //           BluetoothConstants.isConnected = true;
                          //
                          //           Navigator.pop(context);
                          //           Navigator.pushReplacement(
                          //               context,
                          //               MaterialPageRoute(
                          //                 builder: (context) => PowerMain(),
                          //               ));
                          //         } else {
                          //           reconnect();
                          //           Toaster.error(AppLocalizations.of(context)!.passwordNotMatch);
                          //         }
                          //       } catch (e) {
                          //         reconnect();
                          //         Toaster.error(AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                          //       }
                          //     });
                          //   }
                          // }
                        },
                        tittleText: Text(AppLocalizations.of(context)!.connect),
                      ),
                    )
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> searchDialog(Function(List<ScanResult>) updateResults) async {
    TextEditingController searchController = TextEditingController();
    List<ScanResult> filteredResults = List.from(_scanResults);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Center(
                child: Text(
                  AppLocalizations.of(context)!.searchByKeyword,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height / 15,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextFormField(
                      controller: searchController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.all(10),
                        border: InputBorder.none,
                        labelText: AppLocalizations.of(context)!.search,
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchByKey = value;
                          filteredResults = _scanResults
                              .where((result) => result.device.platformName.toLowerCase().contains(value.toLowerCase()))
                              .toList();
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: CancelButton(
                        height: 44,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        tittle: AppLocalizations.of(context)!.cancel,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: PrimaryButton(
                        height: 44,
                        onPressed: () async {
                          fetchAndStartScan();
                          updateResults(filteredResults);
                          Navigator.pop(context);
                        },
                        tittleText: Text(AppLocalizations.of(context)!.search),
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