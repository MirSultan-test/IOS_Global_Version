import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../default/app_bar.dart';
import '../../default/toaster.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../utils/blu_constant.dart';

class SetupPaper extends StatefulWidget {
  const SetupPaper({super.key});

  @override
  State<SetupPaper> createState() => _SetupPaperState();
}

class _SetupPaperState extends State<SetupPaper> {
  String selectCheck = ''; // Default to an empty string
  final TextEditingController _upperGapController = TextEditingController();

  @override
  void initState() {
    super.initState();
    call();
  }

  void call() async {
    await _readGap();
    await _readPaperRecognition();
  }

  @override
  void dispose() {
    _upperGapController.dispose();
    super.dispose();
  }

  void _setGap() async {
    try {
      int upperGap = int.tryParse(_upperGapController.text) ?? 0;
      List<int> command = [0x1B, 0x0A, 0x02, 0x02, 0x53, upperGap];
      BluetoothConstants.characteristicForWrite!.write(command);
    } catch (e) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _readGap() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x02, 0x02, 0x41, 0x4E];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();
      String data = value.map((byte) => byte.toRadixString(16)).join(' ');

      _upperGapController.text = value[5].toString();
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  void _setPaperRecognition() async {
    try {
      int value = selectCheck == AppLocalizations.of(context)!.autoCheck ? 0x00 : 0x01;
      List<int> command = [0x1B, 0x0A, 0x02, 0x03, 0x53, value];
      var characteristic = await getWriteCharacteristic(BluetoothConstants.connectedDevice!);
      await characteristic.write(command);
      Navigator.pop(context);
      DSnackBar.successSnackBar(title: AppLocalizations.of(context)!.setSuccessfully);
    } catch (e) {
      reconnect();
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.checkYourDeviceAndTryAgain);
    }
  }

  Future<void> _readPaperRecognition() async {
    try {
      List<int> command = [0x1B, 0x0A, 0x02, 0x03, 0x41, 0x4E];

      await BluetoothConstants.characteristicForWrite!.write(command);

      List<int> value = await BluetoothConstants.characteristicForRead!.read();
      String data = value.map((byte) => byte.toRadixString(16)).join(' ');

      setState(() {
        if (data[12] == '0') {
          selectCheck = AppLocalizations.of(context)!.autoCheck;
        } else {
          selectCheck = AppLocalizations.of(context)!.noCheck;
        }
      });
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    List<String> paperRecognitionOptions = [AppLocalizations.of(context)!.autoCheck, AppLocalizations.of(context)!.noCheck];

    // Ensure selectCheck is not set to an invalid value
    if (!paperRecognitionOptions.contains(selectCheck)) {
      selectCheck = paperRecognitionOptions[0]; // Set a valid default value
    }

    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: DAppBar.appBar(context, AppLocalizations.of(context)!.setupPaper),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: height * 0.02), // Responsive padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.setPaperGap,
                  style: TextStyle(fontSize: width * 0.05, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
                ),
                SizedBox(height: height * 0.02), // Responsive spacing
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.setupGap,
                      style: TextStyle(fontSize: width * 0.045),
                    ),
                    SizedBox(
                      width: width / 3.1, // Responsive width for TextField
                      child: TextField(
                        controller: _upperGapController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.02), // Responsive spacing
                Text(
                  AppLocalizations.of(context)!.setupFrontAndBackRecognitionPaper,
                  style: TextStyle(fontSize: width * 0.05, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
                ),
                SizedBox(height: height * 0.02), // Responsive spacing
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context)!.paperRecognitionMethod, style: TextStyle(fontSize: width * 0.045)),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey, width: 1.0),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: SizedBox(
                        width: width / 3.1, // Responsive width for Dropdown
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton2<String>(
                            value: selectCheck,
                            icon: const Icon(Icons.arrow_drop_down),
                            onChanged: (newValue) {
                              setState(() {
                                selectCheck = newValue!;
                              });
                            },
                            items: paperRecognitionOptions.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Row(
                                  children: [
                                    Text(
                                      value,
                                      style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.grey),
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                ),
                              );
                            }).toList(),
                            isExpanded: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.02), // Responsive spacing
                Text(
                  AppLocalizations.of(context)!.details,
                  style: TextStyle(fontSize: width * 0.045, fontWeight: FontWeight.bold, color: Color(0xffb004368)),
                ),
                SizedBox(height: height * 0.01), // Responsive spacing
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: '\n• '),
                      TextSpan(text: AppLocalizations.of(context)!.paperD1),
                      const TextSpan(text: '\n\n• '),
                      TextSpan(text: AppLocalizations.of(context)!.paperD2),
                      const TextSpan(text: '\n\n• '),
                      TextSpan(text: AppLocalizations.of(context)!.paperD3),
                    ],
                  ),
                ),
                SizedBox(height: height * 0.02), // Responsive spacing
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding:
                              EdgeInsets.symmetric(horizontal: width * 0.1, vertical: height * 0.02), // Responsive button padding
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {
                          _setGap();
                          _setPaperRecognition();
                        },
                        child: Text(
                          AppLocalizations.of(context)!.set,
                          style: TextStyle(fontSize: width * 0.05),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
