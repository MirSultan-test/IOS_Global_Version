import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../common_function/style/app_bar/app_bar.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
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
    List<String> paperRecognitionOptions = [
      AppLocalizations.of(context)!.autoCheck,
      AppLocalizations.of(context)!.noCheck
    ];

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
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.06, vertical: height * 0.02),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context)!.setPaperGap, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        AppLocalizations.of(context)!.setupGap,
                        style: Theme.of(context).textTheme.bodyLarge,
                        softWrap: true,
                        maxLines: 2, // Allow multiline if needed
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _upperGapController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
                        ),
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: DSizes.spaceBtwItems),
                Text(AppLocalizations.of(context)!.setupFrontAndBackRecognitionPaper,
                    style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(AppLocalizations.of(context)!.paperRecognitionMethod,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ),
                    Expanded(
                      flex: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300, width: 1.0),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton2<String>(
                            hint: Text(
                              selectCheck,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            onChanged: (newValue) {
                              setState(() {
                                selectCheck = newValue!;
                              });
                            },
                            items: paperRecognitionOptions.map<DropdownItem<String>>((String value) {
                              return DropdownItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  style: Theme.of(context).textTheme.bodyMedium,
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
                SizedBox(height: DSizes.spaceBtwItems),
                Text(AppLocalizations.of(context)!.details, style: Theme.of(context).textTheme.titleSmall),
                SizedBox(height: DSizes.spaceBtwItems),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: AppLocalizations.of(context)!.paperD1),
                      const TextSpan(text: '\n\n'),
                      TextSpan(text: AppLocalizations.of(context)!.paperD2),
                      const TextSpan(text: '\n\n'),
                      TextSpan(text: AppLocalizations.of(context)!.paperD3),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: DPaddingTheme.bottomNavigationBarPadding(context),
            child: PrimaryButton(
                height: DSizes.buttonHeight,
                onPressed: () {
                  _setGap();
                  _setPaperRecognition();
                },
                tittleText: Text(AppLocalizations.of(context)!.set)),
          )),
    );
  }
}
