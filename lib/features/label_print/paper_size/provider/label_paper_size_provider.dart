import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../utility/constants/global_variable.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../../data_layer/server/model/label_print/printer_model.dart';
import '../../../../data_layer/server/repository/product/product_repository.dart';

class ThermalLabelPaperSizeProvider extends ChangeNotifier {
  int heightText = 0;
  int widthText = 0;
  String? selectedPaperModel;
  PrintModelClass? selectedPrinterModel;
  TextEditingController widthController = TextEditingController();
  TextEditingController heightController = TextEditingController();

  Timer? _retryTimer;

  Future<void> initData() async {
    final rawDevice = await LocalData.getLocalData<String>('thermalDevice') ?? 'JPW580';
    final hasDevice =
        rawDevice.contains('-') ? rawDevice.substring(0, rawDevice.lastIndexOf('-')) : rawDevice;

    if (printModels.isEmpty) {
      /// Still not fetched — try again later
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(seconds: 2), () {
        initData();
      });
      return;
    }

    /// printModels available
    try {
      selectedPrinterModel =
          printModels.firstWhere((model) => model.modelNo == hasDevice, orElse: () => printModels[0]);

      selectedPaperModel = selectedPrinterModel!.modelNo!;
      widthController.text = selectedPrinterModel!.defaultWidth?.toString() ?? '';
      heightController.text = selectedPrinterModel!.defaultHight?.toString() ?? '';
      widthText = selectedPrinterModel!.defaultWidth ?? 0;
      heightText = selectedPrinterModel!.defaultHight ?? 0;
      printCategory = selectedPrinterModel!.command ?? "esc";

      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing data: $e');
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }
}
