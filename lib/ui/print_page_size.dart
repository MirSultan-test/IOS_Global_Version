import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../created_label_widgets/main/thermal_printer/created_level_main.dart';
import '../default/app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

int heightText = 0;
int widthText = 0;
String category = "esc";

class PrintPageDesign extends StatefulWidget {
  static const routeName = '/printPageDesign';
  const PrintPageDesign({super.key});

  @override
  State<PrintPageDesign> createState() => _PrintPageDesignState();
}

class _PrintPageDesignState extends State<PrintPageDesign> {
  TextEditingController widthController = TextEditingController();
  TextEditingController heightController = TextEditingController();

  List<PrintModelClass>? printModels;
  late int selectedPaperModelIndex;
  late String selectedPaperModel = 'PL-TP876';
  PrintModelClass? selectedPrinterModel;

  Future<List<PrintModelClass>> _fetchModelInfo() async {
    try {
      // Call the API to fetch data
      final response = await http.get(Uri.parse('https://grozziieget.zjweiting.com:8033/tht/allModelInfo'));

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);

        List<PrintModelClass> models = jsonResponse.map((model) => PrintModelClass.fromJson(model)).toList();

        // Save data locally
        await PrintModelClass.saveToLocal(models);

        return models;
      } else {
        debugPrint('API call failed with status code: ${response.statusCode}');
        return await PrintModelClass.loadFromLocal();
      }
    } catch (e) {
      debugPrint('Failed to load model info from API: $e');
      return await PrintModelClass.loadFromLocal();
    }
  }

  Future<void> initData() async {
    try {
      // Await the result of _fetchModelInfo
      printModels = await _fetchModelInfo();

      selectedPaperModelIndex = 0;

      // Set the selected printer model if printModels is not empty
      if (printModels != null && printModels!.isNotEmpty) {
        selectedPrinterModel = printModels![0];

        // Set default width and height
        if (selectedPrinterModel != null) {
          widthController.text = selectedPrinterModel!.defaultWidth?.toString() ?? '';
          heightController.text = selectedPrinterModel!.defaultHight?.toString() ?? '';
          widthText = selectedPrinterModel!.defaultWidth ?? 0;
          heightText = selectedPrinterModel!.defaultHight ?? 0;
        }
      }

      // Update the UI
      setState(() {});
    } catch (e) {
      debugPrint('Error initializing data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    initData();
  }

  void showPickerDialog(BuildContext context) async {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      context: context,
      builder: (BuildContext builder) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.black,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text(
                      AppLocalizations.of(context)!.selectedPaper,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const SizedBox(
                      height: 50,
                      width: 50,
                      child: Icon(
                        Icons.done,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              height: 200.h,
              child: CupertinoPicker(
                itemExtent: 50,
                scrollController: FixedExtentScrollController(initialItem: selectedPaperModelIndex),
                onSelectedItemChanged: (int index) async {
                  selectedPaperModelIndex = index;
                  selectedPrinterModel = printModels?[index];
                  _handlePrinterDeviceSelection(selectedPrinterModel!);
                },
                children: printModels!.map((model) {
                  return Center(
                    child: Text(
                      model.modelNo ?? "",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
          ],
        );
      },
    );
  }

  void _handlePrinterDeviceSelection(PrintModelClass selectedModel) {
    setState(() {
      widthController.text = selectedModel.defaultWidth?.toString() ?? '';
      heightController.text = selectedModel.defaultHight?.toString() ?? '';
      category = selectedModel.command ?? '';
      widthText = int.tryParse(widthController.text) ?? 0;
      heightText = int.tryParse(heightController.text) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: appBar2(AppLocalizations.of(context)!.createLabel, context),
      body: Column(
        children: [
          //Printer Container model
          Container(
            width: double.infinity,
            height: 45.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.of(context)!.printer,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 10),
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      showPickerDialog(context);
                    },
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            showPickerDialog(context);
                          },
                          child: Text(
                            selectedPrinterModel != null
                                ? selectedPrinterModel!.modelNo.toString()
                                : AppLocalizations.of(context)!.selectPrinterDevice,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 15,
                          color: Colors.black54,
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),

          //Width Container
          Container(
            width: double.infinity,
            height: 45.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "${AppLocalizations.of(context)!.width}(mm)",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  width: 50,
                  child: TextField(
                    onChanged: (value) {
                      int enteredWidth = int.tryParse(value) ?? 0;
                      int maxWidth = selectedPrinterModel?.maxWidth ?? 0;

                      if (enteredWidth > maxWidth) {
                        widthController.text = selectedPrinterModel?.defaultWidth?.toString() ?? '';
                        widthText = selectedPrinterModel?.defaultWidth ?? 0;
                      } else {
                        widthText = enteredWidth;
                      }
                    },
                    maxLines: 1,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      hintText: '${AppLocalizations.of(context)!.width} mm',
                      alignLabelWithHint: true,
                    ),
                    controller: widthController,
                    enableInteractiveSelection: false,
                  ),
                ),
              ],
            ),
          ),

          //Height Container
          Container(
            width: double.infinity,
            height: 45.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white70,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  child: Text("${AppLocalizations.of(context)!.height}(mm)",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Container(
                  alignment: Alignment.centerRight,
                  width: 50,
                  child: TextField(
                    onChanged: (value) {
                      int enteredHeight = int.tryParse(value) ?? 0;
                      int maxHeight = selectedPrinterModel?.maxHight ?? 0;

                      if (enteredHeight > maxHeight) {
                        heightController.text = selectedPrinterModel?.defaultHight?.toString() ?? '';
                        heightText = selectedPrinterModel?.defaultHight ?? 0;
                      } else {
                        heightText = enteredHeight;
                      }
                    },
                    maxLines: 1,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      hintText: "${AppLocalizations.of(context)!.height}(mm)",
                      alignLabelWithHint: true,
                    ),
                    controller: heightController,
                    enableInteractiveSelection: false,
                  ),
                ),
              ],
            ),
          ),

          // Confirm button
          Container(
            width: double.infinity,
            height: 60.h,
            margin: REdgeInsets.symmetric(horizontal: 10, vertical: 10),
            padding: const EdgeInsets.all(10),
            child: ElevatedButton(
              onPressed: () {
                if (widthController.text.isEmpty || heightController.text.isEmpty) {
                  Toaster.error('Please input height and width value ');
                } else {
                  heightText = int.parse(heightController.text);
                  widthText = int.parse(widthController.text);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreatedContainerMain(),
                      ));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff004368),
              ),
              child: Text(AppLocalizations.of(context)!.oK),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    widthController.dispose();
    heightController.dispose();
    super.dispose();
  }
}

class PrintModelClass {
  String? modelNo;
  int? defaultHight;
  int? defaultWidth;
  int? maxHight;
  int? maxWidth;
  String? command;

  PrintModelClass({
    this.modelNo,
    this.defaultHight,
    this.defaultWidth,
    this.maxHight,
    this.maxWidth,
    this.command,
  });

  PrintModelClass.fromJson(Map<String, dynamic> json) {
    modelNo = json['modelNo'];
    defaultHight = json['defaultHight'];
    defaultWidth = json['defaultWidth'];
    maxHight = json['maxHight'];
    maxWidth = json['maxWidth'];
    command = json['command'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['modelNo'] = modelNo;
    data['defaultHight'] = defaultHight;
    data['defaultWidth'] = defaultWidth;
    data['maxHight'] = maxHight;
    data['maxWidth'] = maxWidth;
    data['command'] = command;
    return data;
  }

  static Future<void> saveToLocal(List<PrintModelClass> models) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> encodedModels = models.map((model) => jsonEncode(model.toJson())).toList();
    await prefs.setStringList('PrintModels', encodedModels);
  }

  static Future<List<PrintModelClass>> loadFromLocal() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? encodedModels = prefs.getStringList('PrintModels');
    if (encodedModels != null) {
      return encodedModels.map((encodedModel) => PrintModelClass.fromJson(jsonDecode(encodedModel))).toList();
    }
    return [];
  }
}