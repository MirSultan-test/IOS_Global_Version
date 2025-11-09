import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/power_bank/power_main.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../common_function/style/input_field/input_field.dart';
import '../../default/app_bar.dart';
import '../../utility/constants/colors.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDevice2Power extends StatefulWidget {
  const ConnectDevice2Power({super.key});

  @override
  State<ConnectDevice2Power> createState() => _ConnectDevice2PowerState();
}

class _ConnectDevice2PowerState extends State<ConnectDevice2Power> {
  String? targetDeviceId;
  String? scannedResult;
  bool loading = false;
  StreamSubscription? scanSubscription;
  int _seconds = 99;
  Timer? _timer;
  bool startCountDown = false;
  List<int> ReadValue = [];
  var tryConnectTimes = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startQrScan();
    });
  }

  Future<void> _startDeviceScan({int maxRetries = 10}) async {
    int retryCount = 0;
    bool deviceFound = false;

    while (!deviceFound && retryCount < maxRetries) {
      try {
        await FlutterBluePlus.startScan(
          timeout: const Duration(seconds: 4),
          androidUsesFineLocation: true,
        );

        scanSubscription?.cancel(); // Cancel previous subscription
        scanSubscription = FlutterBluePlus.scanResults.listen((results) {
          for (var result in results) {
            if (targetDeviceId != null) {
              List<String> parts = targetDeviceId!.split('\n');
              if (parts.length > 1) {
                String getQrCodeName = parts[0].trim();
                String getLastName = "NameisNull";
                if (getQrCodeName.length > 11) {
                  getLastName = getQrCodeName.substring(getQrCodeName.length - 11);
                }

                if (result.device.platformName.toString().contains(getLastName)) {
                  deviceFound = true;
                  FlutterBluePlus.stopScan();
                  scanSubscription?.cancel();
                  _startCountdown();
                  _onConnectPressed(result.device);
                  return;
                }
              }
            }
          }
        });

        await Future.delayed(const Duration(seconds: 1));
        FlutterBluePlus.stopScan();

        if (!deviceFound) {
          retryCount++;
          await Future.delayed(const Duration(seconds: 5)); // Small delay before retrying
        }
      } catch (e) {
        setState(() => loading = false);
        return;
      }
    }

    if (!deviceFound) {
      setState(() => loading = false);
      //Toaster.error('Device not found after $maxRetries attempts.');
    }
  }

  Future<void> SendPasswordToConnect(BluetoothDevice device, List<int> passwordBytes) async {
    try {
      if (!device.isConnected) {
        await reconnect();
        device = BluetoothConstants.connectedDevice!;
      }
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      BluetoothConstants.characteristicForRead = await getReadCharacteristic(device);

      List<int> commandBytes = [0x1B, 0x0A, 0x02, 0x05, 0x53, ...passwordBytes];

      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
      await Future.delayed(const Duration(seconds: 1));
      ReadValue = await BluetoothConstants.characteristicForRead!.read();
    } catch (e) {
      tryConnectTimes++;
      if (tryConnectTimes < 10) {
        // setState(() => loading = true);
        await Future.delayed(Duration(seconds: 1));
        await SendPasswordToConnect(device, passwordBytes);
        //_onConnectPressed(device);
      } else {
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
        //tryConnectTimes = 0;
        setState(() {});
      }
    }
  }

  void _onConnectPressed(BluetoothDevice device, {int retryCount = 0}) async {
    //print('Try To connect');
    const int maxRetries = 10;
    if (retryCount >= maxRetries) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToSet);
      return;
    }

    try {
      await device.connect();
      BluetoothConstants.connectedDevice = device;
      startCountDown = false;
      setState(() {});
      checkPasswordDialog(context, device);
      BluetoothConstants.characteristicForWrite = await getWriteCharacteristic(device);
      List<int> commandBytes = [0x00];
      await BluetoothConstants.characteristicForWrite!.write(commandBytes);
    } catch (e) {
      await Future.delayed(Duration(seconds: 2), () {
        _onConnectPressed(device, retryCount: retryCount + 1);
      });
    }
  }

  void _startCountdown() {
    startCountDown = true;
    setState(() {});
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        _seconds--;
        if (_seconds <= 1) {
          _seconds = 99;
        }
        setState(() {});
      } else {
        _timer?.cancel();
      }
    });
  }

  Future<void> _startQrScan() async {
    loading = true;
    _seconds = 99;
    _timer?.cancel();
    scannedResult = null;
    setState(() {});

    scannedResult = await FlutterBarcodeScanner.scanBarcode('#ff6666', 'Cancel', true, ScanMode.QR);
    targetDeviceId = scannedResult;

    _startDeviceScan();

    if (scannedResult == null) {
      setState(() => loading = false);
    }
  }

  void checkPasswordDialog(BuildContext context, BluetoothDevice device) {
    final formKey = GlobalKey<FormState>();
    final passwordController = TextEditingController();
    bool _isPasswordVisible = false;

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
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel Button
                    Flexible(
                      child: CancelButton(
                        height: 44.h,
                        onPressed: () {
                          BluetoothConstants.connectedDevice!.disconnect();

                          FlutterBluePlus.stopScan();
                          scanSubscription?.cancel();
                          loading = false;
                          setState(() {});
                          _timer?.cancel();
                          Navigator.pop(context);
                          _startQrScan();
                        },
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

                              await SendPasswordToConnect(device, passwordBytes);

                              if (ReadValue.length == 6 && ReadValue.last == 0) {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setString('savedPasswordPower', passwordController.text);
                                await prefs.setString(
                                    'connectedDeviceId', BluetoothConstants.connectedDevice!.remoteId.toString());

                                LocalData.powerPassword = passwordController.text;
                                BluetoothConstants.isConnected = true;

                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PowerMain(),
                                    ));
                              } else {
                                DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.passwordNotMatch);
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
            _timer?.cancel();

            _startQrScan();
          },
        ),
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
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : Center(
              child: Container(),
            ),
    );
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    scanSubscription?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
