import 'dart:convert';
import '../../../../data_layer/server/repository/product/product_repository.dart';
import '../../../../utility/env.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../utility/constants/global_variable.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../utility/snackbar_toast/snack_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../data_layer/server/model/document_print/dot_model_class.dart';

String musicValue = '0';
class DotLabelPaperSizeProvider extends ChangeNotifier {
  List<DotPrintModelClass>? dotModels;
  int selectedPaperHeightIndex = 0;
  String selectedPaperHeight = '279.4mm(holes 22)';
  TextEditingController widthController = TextEditingController();
  TextEditingController heightController = TextEditingController();
  DotPrintModelClass? selectedPrinterModel;

  DotLabelPaperSizeProvider() {
    _init();
  }

  void _init() async {
    dotModels = dotPrintModels.where((model) => model.type == "Dot").toList();
    heightController = TextEditingController(text: selectedPaperHeight.toString());
    String apiHeight = selectedPaperHeight.split('mm')[0];
    double getHeight = double.tryParse(apiHeight) ?? 0.0;
    int paperHeight = getHeight.toInt() - 5;
    applyDefaultSize(203, paperHeight);

    // get slider mark
    final rawDevice = await LocalData.getLocalData<String>('dotDeviceName') ?? '';
    final hasDevice =
    rawDevice.contains('-') ? rawDevice.substring(0, rawDevice.lastIndexOf('-')) : rawDevice;
    selectedPrinterModel =
        dotPrintModels.firstWhere((model) => model.modelNo == hasDevice, orElse: () => dotPrintModels[0]);
/*    final sliderFlag = selectedPrinterModel!.sliderImageMark ?? "A9999";
    await LocalData.saveLocalData<String>('nativeFlag', sliderFlag);*/

    notifyListeners();
  }

  void showPickerDialog(BuildContext context) async {
    if (dotModels == null || dotModels!.isEmpty) {
      DSnackBar.errorSnackBar(title: '没有可用的纸张尺寸，请重试');
      return;
    }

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
                    onTap: () async {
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
                scrollController: FixedExtentScrollController(initialItem: selectedPaperHeightIndex),
                onSelectedItemChanged: (int index) async {
                  selectedPaperHeightIndex = index;
                  selectedPaperHeight = dotModels![selectedPaperHeightIndex].defaultHeight ?? "";
                  musicValue = dotModels![selectedPaperHeightIndex].musicValue ?? "";

                  String apiHeight = selectedPaperHeight.split('mm')[0];
                  double getHeight = double.tryParse(apiHeight) ?? 0.0;
                  int paperHeight = getHeight.toInt() - 5;
                  dotSelectPaperSize = getHeight;

                  applyDefaultSize(203, paperHeight);
                  labelDefaultSize(203, paperHeight);
                  notifyListeners();
                },
                children: dotModels!.map((model) {
                  return Center(
                    child: Text(
                      model.defaultHeight ?? "",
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

  void applyDefaultSize(int paperWidth, int selectedPaperHeight) {
    // Width should always be 203
    widthController.text = paperWidth.toString();

    // Height should be from selectedPaperHeight
    heightController.text = selectedPaperHeight.toString();
    //notifyListeners();
  }

  void labelDefaultSize(int paperWidth, int selectedPaperHeight) {
    // Width should always be 203
    mainPaperWidth = paperWidth;

    // Height should be from selectedPaperHeight
    mainPaperHeight = selectedPaperHeight;
    //notifyListeners();
  }

  @override
  void dispose() {
    widthController.dispose();
    heightController.dispose();
    super.dispose();
  }
}
