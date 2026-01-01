import 'dart:convert';
import 'package:com.grozziie.printer/common_function/style/button/cancel_button.dart';
import 'package:com.grozziie.printer/features/base_section/view/widgets/search_ip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../attendance_machine/utils/blu_constant.dart';
import '../../../../common_function/style/button/primary_button.dart';
import '../../../../utility/default_sizes/sizes.dart';
import '../../../../utility/local_storage/local_data.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';

void showWifiSettingsBottomSheet(BuildContext context, String device) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: WifiSettingsSheet(device, deviceName: device),
      );
    },
  );
}

class WifiSettingsSheet extends StatefulWidget {
  final String deviceName;
  const WifiSettingsSheet(String device, {super.key, required this.deviceName});

  @override
  _WifiSettingsSheetState createState() => _WifiSettingsSheetState();
}

class _WifiSettingsSheetState extends State<WifiSettingsSheet> {
  final TextEditingController passwordController = TextEditingController();
  String? selectedWifi;
  bool isPasswordVisible = false;
  List<WiFiAccessPoint> wifiList = [];
  late TextEditingController wifiController;
  late FocusNode wifiFocusNode;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    wifiFocusNode = FocusNode();
    loadCurrentConnectedWifi();
    wifiController = TextEditingController(text: selectedWifi ?? '');
    loadWifiList();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      wifiFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    wifiFocusNode.dispose();
    wifiController.dispose();
    passwordController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadCurrentConnectedWifi() async {
    final info = NetworkInfo();
    try {
      final ssid = await info.getWifiName();
      if (ssid != null && ssid.isNotEmpty) {
        final cleanSsid = ssid.replaceAll('"', '');
        setState(() {
          selectedWifi = cleanSsid;
          wifiController.text = cleanSsid;
        });
      }
    } catch (e) {
      //print('Error getting connected WiFi SSID: $e');
    }
  }

  Future<void> loadWifiList() async {
    final canGet = await WiFiScan.instance.canGetScannedResults();
    if (canGet == CanGetScannedResults.yes) {
      await WiFiScan.instance.startScan();
      final results = await WiFiScan.instance.getScannedResults();
      setState(() {
        final uniqueMap = <String, WiFiAccessPoint>{};
        for (var ap in results) {
          if (ap.ssid.isNotEmpty) {
            uniqueMap[ap.ssid] = ap;
          }
        }
        wifiList = uniqueMap.values.toList();
        _syncSelectedWithList();
        setState(() {});
      });
    } else {
      debugPrint("Cannot scan: $canGet");
    }
  }

  void _syncSelectedWithList() {
    if (selectedWifi != null && wifiList.every((ap) => ap.ssid != selectedWifi)) {
      selectedWifi = null; // or add a placeholder item
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: REdgeInsets.all(24),
      controller: scrollController,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context)!.setting, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 20.h),
          Row(children: [
            Icon(Icons.wifi),
            SizedBox(width: 8),
            Text(AppLocalizations.of(context)!.setPaperWifi, style: TextStyle(fontSize: 16, color: Colors.black87)),
          ]),
          SizedBox(height: 20.h),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.all(12),
            child: Form(
              key: _formKey,
              child: Column(children: [
                RawAutocomplete<String>(
                  textEditingController: wifiController,
                  focusNode: wifiFocusNode,
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    final input = textEditingValue.text.toLowerCase();
                    final allOptions = wifiList.map((e) => e.ssid).where((e) => e.isNotEmpty);
                    if (input.isEmpty) return allOptions;
                    return allOptions.where((ssid) => ssid.toLowerCase().contains(input));
                  },
                  onSelected: (String selection) {
                    setState(() {
                      selectedWifi = selection;
                      wifiController.text = selection;
                    });
                  },
                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                    return TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: AppLocalizations.of(context)!.wifiName,
                        suffixIcon: GestureDetector(
                            onTap: () {
                              wifiController.text = '';
                              wifiController.selection = TextSelection.fromPosition(
                                TextPosition(offset: wifiController.text.length),
                              );
                              FocusScope.of(context).requestFocus(focusNode);
                            },
                            child: Icon(
                              Icons.arrow_drop_down_sharp,
                              size: 30,
                            )),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppLocalizations.of(context)!.name;
                        }
                        return null;
                      },
                      onChanged: (val) {
                        selectedWifi = val;
                      },
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 1,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.19,
                            maxWidth: MediaQuery.of(context).size.width * 0.81,
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final option = options.elementAt(index);
                              return ListTile(
                                dense: true,
                                title: Text(option),
                                onTap: () => onSelected(option),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 15.h),
                TextFormField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: AppLocalizations.of(context)!.password,
                    suffixIcon: IconButton(
                      icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return AppLocalizations.of(context)!.enterPassword;
                    } else if (value.length < 8 || value.length > 63) {
                      return AppLocalizations.of(context)!.enterValidPassword;
                    }
                    return null;
                  },
                ),
              ]),
            ),
          ),
          SizedBox(height: 20.h),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${AppLocalizations.of(context)!.note}\n',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.pleaseCheck,
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.restart,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)!.paperInside,
                ),
              ],
            ),
            textAlign: TextAlign.left,
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Flexible(
                child: CancelButton(
                  onPressed: () async {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (context) => SearchIp(
                                deviceName: widget.deviceName,
                              )),
                      (Route<dynamic> route) => false,
                    );
                  },
                  height: DSizes.buttonHeight,
                  tittle: AppLocalizations.of(context)!.skip,
                ),
              ),
              const SizedBox(
                width: DSizes.spaceBtwItems,
              ),
              Flexible(
                child: PrimaryButton(
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState?.validate() != true) return;
                    final ssid = selectedWifi ?? '';
                    final password = passwordController.text.trim();

                    if (widget.deviceName == 'thermalDevice') {
                      try {
                        final wifiBytes = convertWifiCredentialsToByteArray11(ssid, password);
                        print(wifiBytes);
                        print(BluetoothConstants.connectedDevice!);
                        BluetoothConstants.characteristicForWrite =
                            await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
                        print(BluetoothConstants.characteristicForWrite);
                        print(BluetoothConstants.connectedDevice);

                        if (BluetoothConstants.characteristicForWrite != null) {
                          await BluetoothConstants.characteristicForWrite!.write(wifiBytes);
                          print('ssid $ssid');
                          await LocalData.saveLocalData('wifiForThermal', ssid);
                          await LocalData.saveLocalData('passwordForThermal', password);

                          print('come 1');

                          Navigator.of(context).pop(); // Close BottomSheet
                          await Future.delayed(Duration(milliseconds: 100));
                          print('come 2');
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                                builder: (_) => SearchIp(
                                      deviceName: widget.deviceName,
                                    )),
                          );
                        } else {
                          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                        }
                      } catch (e) {
                        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                      }
                    } else {
                      try {
                        final wifiBytes = convertWifiCredentialsToByteArray11(ssid, password);
                        print(wifiBytes);
                        print(BluetoothConstants.connectedDevice!);
                        BluetoothConstants.characteristicForWrite =
                            await getWriteCharacteristic(BluetoothConstants.connectedDevice!);

                        if (BluetoothConstants.characteristicForWrite != null) {
                          await BluetoothConstants.characteristicForWrite!.write(wifiBytes);
                          await LocalData.saveLocalData('wifiForDot', ssid);
                          await LocalData.saveLocalData('passwordForDot', password);

                          print('come 1');

                          Navigator.of(context).pop(); // Close BottomSheet
                          await Future.delayed(Duration(milliseconds: 100));
                          print('come 2');
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                                builder: (_) => SearchIp(
                                      deviceName: widget.deviceName,
                                    )),
                          );
                        } else {
                          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                        }
                      } catch (e) {
                        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
                      }
                    }
                  },
                  height: DSizes.buttonHeight,
                  tittleText: Text(AppLocalizations.of(context)!.set),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }

  List<int> convertWifiCredentialsToByteArray11(String wifiName, String wifiPassword) {
    List<int> wifiByte = [];

    wifiByte.add(0x1B);
    wifiByte.add(0x0B);
    wifiByte.add(0x0E);

    wifiByte.addAll(utf8.encode(wifiName));
    wifiByte.add(0x0B);
    wifiByte.addAll(utf8.encode(wifiPassword));

    wifiByte.add(0x0A);

    return wifiByte;
  }
}
