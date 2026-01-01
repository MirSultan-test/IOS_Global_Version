import 'package:com.grozziie.printer/attendance_machine/salary_details/select_model.dart';
import 'package:com.grozziie.printer/common_function/style/app_bar/app_bar.dart';
import 'package:com.grozziie.printer/common_function/style/button/primary_button.dart';
import 'package:com.grozziie.printer/utility/default_sizes/sizes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sn_progress_dialog/progress_dialog.dart';
import '../../utility/constants/global_variable.dart';
import '../../utility/snackbar_toast/snack_bar.dart';
import '../../utility/theme/custom_themes/bottom_nav_bar_theme.dart';
import '../database/attendance_db.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'database/insert_local_data_class.dart';
import 'dart:ui' as ui;
import 'database/template_database_helper.dart';
import 'model/local_main_widget_container_model.dart';
import 'model/local_widget_container_model.dart';

class DefaultTableModel extends StatefulWidget {
  final int? mainContainerId;
  final int? getContainerWidth;
  final int? getContainerHeight;

  const DefaultTableModel({
    super.key,
    this.mainContainerId,
    this.getContainerWidth,
    this.getContainerHeight,
  });
  @override
  _DefaultTableModelState createState() => _DefaultTableModelState();
}

class _DefaultTableModelState extends State<DefaultTableModel> {
  Map<String, int> options = {};
  List<Map<String, String>> tableData = [];
  final TextEditingController _newOptionController = TextEditingController();
  final DatabaseHelper dbHelper = DatabaseHelper();
  final TextEditingController inputSaveController = TextEditingController();
  FocusNode inputFocusNode = FocusNode();
  final Map<String, bool> selectedOptions = {};
  GlobalKey globalKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadOptions();
    _loadSelectedOptions();
  }

  Map<String, String> displayToEnglishMap = {
    'name': 'name',
    'normalOvertime': 'normalOvertime',
    'weekendOvertime': 'weekendOvertime',
    'holidayOvertime': 'holidayOvertime',
    'lateCount': 'lateCount',
    'earlyDepartureCount': 'earlyDepartureCount',
    'totalLatenessHours': 'totalLatenessHours',
    'missedPunch': 'missedPunch',
    'noReasonFull': 'noReasonFull',
    'standardPay': 'standardPay',
    'overtimePay': 'overtimePay',
    'grandTotalPay': 'grandTotalPay'
  };

  Future<void> _loadSelectedOptions() async {
    if (widget.mainContainerId != null) {
      final loadedOptions = await DatabaseHelper()
          .loadSelectedOptions(widget.mainContainerId!.toInt());
      setState(() {
        selectedOptions.addAll(loadedOptions);
        tableData = loadedOptions.entries
            .where((entry) => entry.value)
            .map((entry) => {
                  'Option': entry.key, // Keep original English key
                  'Value': '',
                  'DisplayOption': _translateOption(
                      entry.key, context), // Add translated display value
                })
            .toList();
      });
    }
  }

  String _translateOption(String option, BuildContext context) {
    switch (option) {
      case 'name':
        return AppLocalizations.of(context)!.name;
      case 'normalOvertime':
        return AppLocalizations.of(context)!.normalOvertime;
      case 'weekendOvertime':
        return AppLocalizations.of(context)!.weekendOvertime;
      case 'holidayOvertime':
        return AppLocalizations.of(context)!.holidayOvertime;
      case 'lateCount':
        return AppLocalizations.of(context)!.lateCount;
      case 'earlyDepartureCount':
        return AppLocalizations.of(context)!.earlyDepartureCount;
      case 'totalLatenessHours':
        return AppLocalizations.of(context)!.totalLatenessHours;
      case 'missedPunch':
        return AppLocalizations.of(context)!.missedPunch;
      case 'noReasonFull':
        return AppLocalizations.of(context)!.noReasonFull;
      case 'standardPay':
        return AppLocalizations.of(context)!.standardPay;
      case 'overtimePay':
        return AppLocalizations.of(context)!.overtimePay;
      case 'grandTotalPay':
        return AppLocalizations.of(context)!.grandtotalPay;
      default:
        return option;
    }
  }

  /// local and server retrieve function
  Future<void> getLocalServerRetrieveFunction2() async {
    await retrieveLocalAllWidgetContainers2(widget.mainContainerId ?? 0);
  }

  // Load options from the database
  Future<void> _loadOptions() async {
    final data = await getIdNames();
    setState(() {
      for (var row in data) {
        String idName = row['id_name']; // Extract id_name
        int id = row['id_index']; // Extract id_index
        options[idName] = id;
      }
    });
  }

  Future<List<Map<String, dynamic>>> getIdNames() async {
    final db = await dbHelper.database;
    return await db.query(
      'headerTable',
      columns: ['id_name', 'id_index'],
    );
  }

  void _addNewOption(String newOption) async {
    if (newOption.isNotEmpty && !options.containsKey(newOption)) {
      setState(() {
        options[newOption] = options.length + 1;
      });

      final db = await dbHelper.database;
      await db.insert(
        'headerTable',
        {
          'id_name': newOption,
        },
      );
    }
  }

  void _updateTableData(String option, bool isChecked) {
    setState(() {
      if (isChecked) {
        String englishOption = displayToEnglishMap[option] ?? option;
        textCodes.add(englishOption); // Store English version
        tableData.add({
          'Option': englishOption, // Store English version
          'Value': '',
          'DisplayOption': _translateOption(
              englishOption, context), // Store translated version
        });
      } else {
        String englishOption = displayToEnglishMap[option] ?? option;
        textCodes.remove(englishOption);
        tableData.removeWhere((row) => row['Option'] == englishOption);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          DAppBar.appBar(context, AppLocalizations.of(context)!.selectModel),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.selectedOptionsTable,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              RepaintBoundary(
                key: globalKey,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    border: TableBorder.all(color: Colors.black87, width: 1.5),
                    columnWidths: {
                      0: FixedColumnWidth(170.w),
                      1: FixedColumnWidth(170.w),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text(
                              AppLocalizations.of(context)!.option,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Text(
                              AppLocalizations.of(context)!.value,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      if (tableData.isNotEmpty)
                        ...tableData.map((row) {
                          return TableRow(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  _translateOption(
                                      row['Option'] ?? '', context),
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  row['value'] ?? '',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          );
                        }).toList()
                      else
                        const TableRow(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                '',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            SizedBox.shrink(),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: DSizes.defaultSpace),
              Row(
                children: [
                  Flexible(
                    flex: 3,
                    child: TextField(
                      controller: _newOptionController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.enterNewOption,
                        labelStyle: TextStyle(
                          fontSize: 16, // Adjust the label font size
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child: PrimaryButton(
                        height: DSizes.buttonHeight,
                        onPressed: () {
                          _addNewOption(_newOptionController.text.trim());
                          _newOptionController.clear();
                        },
                        tittleText: Text(AppLocalizations.of(context)!.add)),
                  )
                  // ElevatedButton.icon(
                  //   onPressed: () {
                  //     _addNewOption(_newOptionController.text.trim());
                  //     _newOptionController.clear();
                  //   },
                  //   icon: const Icon(Icons.add),
                  //   label: Text(AppLocalizations.of(context)!.add),
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Theme.of(context).primaryColor,
                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  //   ),
                  // ),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems),
              ListView(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                children: options.keys.map((option) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    elevation: 0.2,
                    child: CheckboxListTile(
                      title: Text(
                        _translateOption(option, context),
                        style: const TextStyle(fontSize: 16),
                      ),
                      value: selectedOptions[option] ?? false,
                      activeColor: Theme.of(context).primaryColor,
                      onChanged: (bool? value) {
                        if (value != null) {
                          if (value &&
                              selectedOptions.values
                                      .where((isChecked) => isChecked)
                                      .length >=
                                  10) {
                            DSnackBar.errorSnackBar(
                                title: AppLocalizations.of(context)!
                                    .youCanSelectUpTo10OptionsOnly);
                            return;
                          }
                          setState(() {
                            selectedOptions[option] = value;
                            _updateTableData(option, value);
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: buildBottomAppBarButton(),
    );
  }

  buildBottomAppBarButton() {
    return Padding(
        padding: DPaddingTheme.bottomNavigationBarPadding(context),
        child: widget.mainContainerId == null
            ? PrimaryButton(
                height: DSizes.buttonHeight,
                onPressed: () {
                  localSaveContainerData();
                },
                tittleText: Text(AppLocalizations.of(context)!.save),
              )
            : PrimaryButton(
                height: DSizes.buttonHeight,
                onPressed: () async {
                  await localUpdateContainerData(widget.mainContainerId ?? 0);
                  Navigator.pop(context);
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (context) => SelectModel()));
                },
                tittleText: Text(AppLocalizations.of(context)!.update),
              ));
  }

  Future<void> localUpdateContainerData(int existingContainerId) async {
    ProgressDialog? pd;

    try {
      pd = ProgressDialog(context: context);
      pd.show(
          max: 100, msg: '${AppLocalizations.of(context)!.labelUpdating}...');

      ui.Image? saveBitmapImage = await convertWidgetToImage();

      if (saveBitmapImage != null) {
        Uint8List? saveBitmapImageData =
            await convertImageToData(saveBitmapImage);

        if (saveBitmapImageData != null) {
          // Retrieve the existing container and update its details
          MainContainerModelClass2? existingContainer =
              await LocalDataBaseSave2.getMainContainerById2(
                  existingContainerId);

          if (existingContainer != null) {
            MainContainerModelClass2 containerToUpdate =
                MainContainerModelClass2(
              id: existingContainer.id,
              containerName: existingContainer.containerName,
              containerWidth: existingContainer.containerWidth,
              containerHeight: existingContainer.containerHeight,
              containerImageBitmapData: saveBitmapImageData,
            );
            // Update the container's data (image and size)
            await LocalDataBaseSave2.updateMainContainer2(containerToUpdate);

            await DatabaseHelper()
                .deleteOptionsByContainer(existingContainer.id!);

            for (var entry in selectedOptions.entries.where((e) => e.value)) {
              int? id = options[entry.key];
              await DatabaseHelper().saveOrUpdateOption(
                  existingContainer.id!, entry.key, id!, true);
            }
          } else {
            debugPrint(
                "Error: Main container with ID $existingContainerId not found");
          }
        }
      }

      // Retrieve the widgets for the existing container
      List<WidgetContainerModelClass2> widgetsToUpdate =
          await LocalDataBaseSave2.retrieveAllWidgetContainers2(
              existingContainerId);

      // First, delete all previous widgets associated with the container
      for (var widget in widgetsToUpdate) {
        await LocalDataBaseSave2.deleteWidgetContainer2(widget.id ?? 0);
        debugPrint('Delete successfully: ${widget.id ?? 0}');
      }

      // Insert the new widget data for this container (if necessary)
      bool success =
          await LocalDataBaseSave2.insertWidgetContainer2(existingContainerId);

      if (success) {
        DSnackBar.successSnackBar(
            title: AppLocalizations.of(context)!.dataSavedSuccessfully);
        pd.close();
      } else {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.errorUpdatingData);
      }
    } catch (e) {
      debugPrint("Error updating container data: $e");
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.errorUpdatingData);
    }
  }

  /// local retrieve function
  Future<void> retrieveLocalAllWidgetContainers2(int mainContainerId) async {
    try {
      final containerId = mainContainerId;

      List<WidgetContainerModelClass2> widgetContainers =
          await LocalDataBaseSave2.retrieveAllWidgetContainers2(containerId);

      if (widgetContainers.isNotEmpty) {
        for (var widgetData in widgetContainers) {
          final getAddData = widgetData.contentData;

          switch (widgetData.type) {
            case 'Text':
              textCodes.add(getAddData);
              break;
          }
        }
      } else {
        if (kDebugMode) {
          print(
              'No widget containers found for Main Container ID: $containerId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error retrieving containers: $e');
      }
    }
  }

  Future<void> localSaveContainerData() async {
    ProgressDialog? pd;
    pd = ProgressDialog(context: context);

    try {
      ui.Image? saveBitmapImage = await convertWidgetToImage();
      if (saveBitmapImage == null) {
        debugPrint("Error converting widget to ui.Image");
        return;
      }

      String? containerName = await _saveInputDialog();
      if (containerName!.trim().isEmpty) {
        return;
      }

      bool exists =
          await TemplateDatabaseHelper2.doesContainerNameExist(containerName);
      if (exists) {
        DSnackBar.errorSnackBar(
            title: AppLocalizations.of(context)!.containerNameAlreadyExists);
        return;
      }

      pd.show(max: 100, msg: '${AppLocalizations.of(context)!.labelSaving}...');

      Uint8List? saveBitmapImageData =
          await convertImageToData(saveBitmapImage);
      if (saveBitmapImageData == null) {
        debugPrint("Error converting image to Uint8List");
        return;
      }

      int? mainContainerId = await LocalDataBaseSave2.insertMainContainer2(
        containerName,
        120,
        75,
        saveBitmapImageData,
      );

      if (mainContainerId <= 0) {
        debugPrint("Error inserting into MainContainerTable");
        return;
      }

      // Save English values to database
      for (var entry in selectedOptions.entries.where((e) => e.value)) {
        String englishKey = displayToEnglishMap[entry.key] ?? entry.key;
        int? id = options[englishKey];
        await DatabaseHelper()
            .saveOrUpdateOption(mainContainerId, englishKey, id!, true);
      }

      await Future.delayed(const Duration(milliseconds: 500));
      DSnackBar.successSnackBar(
          title: AppLocalizations.of(context)!.dataSavedSuccessfully);
      pd.close();

      Navigator.pop(context);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SelectModel()),
      );
    } catch (e) {
      debugPrint("Error saving container data: $e");
      DSnackBar.errorSnackBar(
          title: AppLocalizations.of(context)!.errorUpdatingData);
    }
  }

  Future<String?> _saveInputDialog() async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            inputFocusNode.unfocus();
            Navigator.of(context).pop(null);
            return false;
          },
          child: Dialog(
            alignment: Alignment.bottomCenter,
            insetPadding: REdgeInsets.symmetric(vertical: 5, horizontal: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              margin: REdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(10.r)),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.6,
                    child: TextField(
                      textAlign: TextAlign.center,
                      autofocus: true,
                      controller: inputSaveController,
                      textInputAction: TextInputAction.newline,
                      maxLines: null,
                      decoration: InputDecoration(
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        hintText: AppLocalizations.of(context)!
                            .writeContainerTextHere,
                      ),
                    ),
                  ),
                  Flexible(
                      child: const Text('(30)',
                          style: TextStyle(color: Colors.blue))),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(inputSaveController.text);
                    },
                    child: Text(AppLocalizations.of(context)!.confirm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<Uint8List?> convertImageToData(ui.Image image) async {
    try {
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error converting image to data: $e');
      return null;
    }
  }

  Future<ui.Image?> convertWidgetToImage() async {
    try {
      RenderRepaintBoundary boundary =
          globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      return image;
    } catch (e) {
      debugPrint('Error capturing container convert to bitmap: $e');
      return null;
    }
  }
}
