import 'dart:async';
import 'package:com.grozziie.printer/attendance_machine/utils/blu_constant.dart';
import 'package:com.grozziie.printer/features/power_bank/power_main.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common_function/style/button/cancel_button.dart';
import '../../common_function/style/button/primary_button.dart';
import '../../default/app_bar.dart';
import '../../route/route_name.dart';
import '../../utility/constants/colors.dart';
import '../../utility/snackbar_toast/snack_bar.dart';

class ConnectDevice2Power extends StatefulWidget {
  const ConnectDevice2Power({super.key});

  @override
  State<ConnectDevice2Power> createState() => _ConnectDevice2PowerState();
}

class _ConnectDevice2PowerState extends State<ConnectDevice2Power> {
  String? targetDeviceId;
  MobileScannerController controller = MobileScannerController();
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
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.yourQRcodeDoesNotMatch);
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
    controller = MobileScannerController();
    loading = true;
    _seconds = 99;
    _timer?.cancel();
    setState(() {});

    scannedResult = null;
    controller.stop();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.scan),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                  setState(() => loading = false);
                },
              ),
            ],
          ),
          content: AspectRatio(
            aspectRatio: 1,
            child: MobileScanner(
              controller: controller,
              onDetect: (capture) async {
                final barcode = capture.barcodes.isNotEmpty ? capture.barcodes.first : null;
                if (barcode != null && barcode.rawValue != null) {
                  Navigator.of(context).pop();
                  setState(() {
                    scannedResult = barcode.rawValue!;
                    targetDeviceId = scannedResult;
                  });

                  _startDeviceScan();
                }
              },
            ),
          ),
        );
      },
    );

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
                          controller.stop();
                          Navigator.pop(context);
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
                                await prefs.setString('connectedDeviceId',
                                    BluetoothConstants.connectedDevice!.remoteId.toString());

                                LocalData.powerPassword = passwordController.text;
                                BluetoothConstants.isConnected = true;

                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PowerMain(),
                                    ));
                              } else {
                                DSnackBar.errorSnackBar(
                                    title: AppLocalizations.of(context)!.passwordNotMatch);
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushNamed(context, RouteNames.mainScreen);
        }
      },
      child: Scaffold(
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
                                    style: TextStyle(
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
      ),
    );
  }

  @override
  void dispose() {
    FlutterBluePlus.stopScan();
    scanSubscription?.cancel();
    _timer?.cancel();
    controller.dispose();
    super.dispose();
  }
}
