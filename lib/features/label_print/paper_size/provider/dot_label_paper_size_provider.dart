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

  DotLabelPaperSizeProvider() {
    _init();
  }

  void _init() async {
    dotModels = dotPrintModels.where((model) => model.type == "Dot").toList();
    heightController = TextEditingController(text: selectedPaperHeight.toString());
    String apiHeight = selectedPaperHeight.split('mm')[0];
    double getHeight = double.tryParse(apiHeight) ?? 0.0;
    int paperHeight = getHeight.toInt() - 5;
    updatePaperSize(203, paperHeight);
    notifyListeners();
  }

  void showPickerDialog(BuildContext context) {
    if (dotModels!.isEmpty) {
      DSnackBar.errorSnackBar(title: 'No paper size available, please try again');
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (context) => _buildPickerDialog(context),
    );
  }

  Widget _buildPickerDialog(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        _buildPicker(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 24, height: 24),
          Text(AppLocalizations.of(context)!.selectedPaper,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22)),
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.close, size: 24, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildPicker(BuildContext context) {
    return SizedBox(
      height: 200,
      child: CupertinoPicker(
        itemExtent: 50,
        scrollController: FixedExtentScrollController(initialItem: selectedPaperHeightIndex),
        onSelectedItemChanged: _onPaperSelected,
        children: dotModels!.map((model) => Center(child: Text(model.defaultHeight ?? ""))).toList(),
      ),
    );
  }

  void _onPaperSelected(int index) {
    selectedPaperHeightIndex = index;
    dotSelectPaperIndex = index;
    selectedPaperHeight = dotModels![index].defaultHeight ?? "";
    musicValue = dotModels![selectedPaperHeightIndex].musicValue ?? "";

    String heightText = selectedPaperHeight.split('mm')[0];
    double paperHeight = double.tryParse(heightText) ?? 0.0;
    dotSelectPaperSize = paperHeight;

    updatePaperSize(203, paperHeight.toInt() - 5);
    notifyListeners();
  }

  void updatePaperSize(int width, int height) {
    widthController.text = width.toString();
    heightController.text = height.toString();
    mainPaperWidth = width;
    mainPaperHeight = height;
  }

  @override
  void dispose() {
    widthController.dispose();
    heightController.dispose();
    super.dispose();
  }
}
